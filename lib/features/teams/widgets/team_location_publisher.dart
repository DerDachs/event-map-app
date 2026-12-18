import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../providers/user_provider.dart';
import '../../location/my_location.dart';
import '../../navigation/logic/geo_math.dart';
import '../providers/team_provider.dart';
import '../services/team_location_service.dart';

/// While the user shares their location with their team, writes the position
/// to Firestore – at most every 15 s, or sooner after 15 m of walking – also
/// with the app in the background (iOS, see [sharePositionProvider]). Stands
/// still, a heartbeat refreshes the position so friends do not drop off the
/// map. Ends sharing by itself when time is up.
class TeamLocationPublisher extends ConsumerStatefulWidget {
  final String eventId;
  final Widget child;

  const TeamLocationPublisher({super.key, required this.eventId, required this.child});

  @override
  ConsumerState<TeamLocationPublisher> createState() => _TeamLocationPublisherState();
}

class _TeamLocationPublisherState extends ConsumerState<TeamLocationPublisher> {
  DateTime? _lastSent;
  Position? _lastPosition;
  Timer? _expiry;
  Timer? _heartbeat;

  @override
  void dispose() {
    _expiry?.cancel();
    _heartbeat?.cancel();
    super.dispose();
  }

  Future<void> _send(String teamId, DateTime until, Position p, {bool force = false}) async {
    final now = DateTime.now();
    if (now.isAfter(until)) return _stop(teamId);
    final last = _lastPosition;
    final elapsed = _lastSent == null ? null : now.difference(_lastSent!);
    final moved = last == null ? double.infinity : distanceMeters(last.latitude, last.longitude, p.latitude, p.longitude);
    if (!force && elapsed != null && elapsed.inSeconds < 15 && !(moved >= 15 && elapsed.inSeconds >= 5)) return;

    final profile = ref.read(userProfileProvider).valueOrNull;
    if (profile == null) return;
    _lastSent = now;
    _lastPosition = p;
    try {
      await ref.read(teamLocationServiceProvider).publish(
            teamId: teamId,
            uid: profile.uid,
            name: profile.name ?? '',
            avatar: profile.profilePicture,
            latitude: p.latitude,
            longitude: p.longitude,
            sharingUntil: until,
          );
    } catch (_) {
      // Next position update tries again.
      _lastSent = null;
    }
  }

  Future<void> _stop(String teamId) async {
    final uid = ref.read(userProfileProvider).valueOrNull?.uid;
    await ref.read(shareUntilProvider(teamId).notifier).stop();
    if (uid != null) {
      try {
        await ref.read(teamLocationServiceProvider).stop(teamId, uid);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final team = ref.watch(myTeamProvider(widget.eventId)).valueOrNull;
    final until = team == null ? null : ref.watch(shareUntilProvider(team.id));
    _expiry?.cancel();
    _heartbeat?.cancel();
    if (team != null && until != null) {
      _expiry = Timer(until.difference(DateTime.now()) + const Duration(seconds: 1), () => _stop(team.id));
      // Friends only see positions younger than 15 minutes (TeamLocation.isLive).
      _heartbeat = Timer.periodic(const Duration(minutes: 3), (_) {
        final p = _lastPosition;
        if (p != null) _send(team.id, until, p, force: true);
      });
      ref.listen<AsyncValue<Position>>(sharePositionProvider, (_, next) {
        final p = next.valueOrNull;
        if (p != null) _send(team.id, until, p);
      });
    }
    return widget.child;
  }
}
