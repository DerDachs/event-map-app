import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../providers/user_provider.dart';
import '../../events/providers/event_provider.dart';
import '../../events/screens/event_page.dart';
import '../logic/invite_link.dart';
import '../providers/team_provider.dart';
import '../services/team_service.dart';

/// Opens team invitations: a tapped link (marketmate://join?code=… from the
/// invite page) asks to join the team and then shows its market. Wraps the
/// signed-in home, so links that arrive before login wait until then.
class InviteListener extends ConsumerStatefulWidget {
  final Widget child;

  const InviteListener({super.key, required this.child});

  @override
  ConsumerState<InviteListener> createState() => _InviteListenerState();
}

class _InviteListenerState extends ConsumerState<InviteListener> {
  /// Codes already handled in this app session (the initial link is
  /// reported again after rebuilds).
  static final _handled = <String>{};
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    final appLinks = AppLinks();
    appLinks.getInitialLink().then((uri) {
      if (uri != null) _onLink(uri);
    }).catchError((_) {});
    _links = appLinks.uriLinkStream.listen(_onLink, onError: (_) {});
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  void _onLink(Uri uri) {
    final code = inviteCodeFrom(uri);
    if (code == null || !_handled.add(code)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _handle(code));
  }

  void _snack(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _handle(String code) async {
    final uid = ref.read(userProfileProvider).valueOrNull?.uid;
    if (uid == null || !mounted) return;
    final l = context.l10n;
    final teams = ref.read(teamServiceProvider);
    final team = await teams.previewByCode(code).then<TeamPreview?>((t) => t).catchError((_) => null);
    if (team == null) return _snack(l.inviteNotFound);
    final event = await ref.read(eventServiceProvider).getEventById(team.eventId);
    if (event == null) return _snack(l.inviteNotFound);
    if (!mounted) return;

    if (!team.isMember) {
      final mine = await teams.watchTeamOfUser(event.id, uid).first.catchError((_) => null);
      if (!mounted) return;
      if (mine != null) return _snack(l.inviteOtherTeam);

      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.inviteJoinTitle),
          content: Text(l.inviteJoinText(team.name, event.name)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.inviteJoinAction)),
          ],
        ),
      );
      if (ok != true) return;
      try {
        await ref.read(eventServiceProvider).joinEvent(event.id, uid);
        await teams.joinByCode(code, event.id);
      } on TeamException {
        return _snack(l.inviteNotFound);
      } catch (e) {
        return _snack(l.joinFailed('$e'));
      }
      _snack(l.teamWelcome(team.name));
    } else {
      _snack(l.inviteAlreadyMember);
    }
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventPage(event: event)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
