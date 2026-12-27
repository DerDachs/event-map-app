import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/profile.dart';
import '../../../data/models/team.dart';
import '../../../providers/user_provider.dart';
import '../services/team_service.dart';

final teamServiceProvider = Provider<TeamService>((ref) {
  return TeamService(FirebaseFirestore.instance, FirebaseFunctions.instanceFor(region: 'europe-west3'));
});

/// The signed-in user's team at an event, kept in sync with Firestore.
final myTeamProvider = StreamProvider.family<Team?, String>((ref, eventId) {
  final uid = ref.watch(userProfileProvider).valueOrNull?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(teamServiceProvider).watchTeamOfUser(eventId, uid);
});

/// Names and avatars of a team's members. The key holds the member IDs too, so
/// the list reloads when somebody joins or leaves.
final teamMembersProvider =
    FutureProvider.family<List<UserProfile>, ({String teamId, String memberIds})>((ref, key) {
  if (key.memberIds.isEmpty) return Future.value(const []);
  return ref.watch(teamServiceProvider).fetchMembers(key.teamId);
});
