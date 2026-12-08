import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/team_location.dart';

/// Sharing lasts at most this long, then it switches itself off.
const shareDuration = Duration(hours: 4);

/// Shared positions of a team, in teams/{teamId}/locations/{uid}. Only team
/// members may read them (firestore.rules); a member writes only their own.
class TeamLocationService {
  final FirebaseFirestore _db;

  TeamLocationService(this._db);

  CollectionReference<Map<String, dynamic>> _locations(String teamId) =>
      _db.collection('teams').doc(teamId).collection('locations');

  Stream<List<TeamLocation>> watch(String teamId) => _locations(teamId).snapshots().map((snap) => [
        for (final d in snap.docs)
          if (TeamLocation.fromMap(d.id, d.data()) case final loc?) loc,
      ]);

  Future<void> publish({
    required String teamId,
    required String uid,
    required String name,
    required String? avatar,
    required double latitude,
    required double longitude,
    required DateTime sharingUntil,
  }) =>
      _locations(teamId).doc(uid).set({
        'lat': latitude,
        'lng': longitude,
        'name': name,
        'avatar': avatar,
        'updatedAt': FieldValue.serverTimestamp(),
        'sharingUntil': Timestamp.fromDate(sharingUntil),
      });

  /// Removes the position: nothing stays stored once sharing ends.
  Future<void> stop(String teamId, String uid) => _locations(teamId).doc(uid).delete();
}

final teamLocationServiceProvider = Provider((ref) => TeamLocationService(FirebaseFirestore.instance));

/// Live positions of the team's members.
final teamLocationsProvider = StreamProvider.autoDispose.family<List<TeamLocation>, String>(
  (ref, teamId) => ref.watch(teamLocationServiceProvider).watch(teamId),
);

/// Until when this device shares its position with [teamId]; null = not sharing.
/// Kept on the device so sharing survives restarts but ends on its own.
class ShareUntilNotifier extends StateNotifier<DateTime?> {
  final String teamId;

  ShareUntilNotifier(this.teamId) : super(null) {
    _load();
  }

  String get _key => 'share_location_until_$teamId';

  Future<void> _load() async {
    final ms = (await SharedPreferences.getInstance()).getInt(_key);
    final until = ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    if (mounted) state = until != null && until.isAfter(DateTime.now()) ? until : null;
  }

  Future<void> start() async {
    final until = DateTime.now().add(shareDuration);
    await (await SharedPreferences.getInstance()).setInt(_key, until.millisecondsSinceEpoch);
    state = until;
  }

  Future<void> stop() async {
    await (await SharedPreferences.getInstance()).remove(_key);
    state = null;
  }
}

final shareUntilProvider = StateNotifierProvider.family<ShareUntilNotifier, DateTime?, String>(
  (ref, teamId) => ShareUntilNotifier(teamId),
);
