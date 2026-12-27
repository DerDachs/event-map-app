import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../../data/models/profile.dart';
import '../../../data/models/team.dart';

class TeamException implements Exception {
  final String message;

  /// 'not-found' or 'other-market', for translated messages in the UI.
  final String code;
  TeamException(this.message, this.code);
  @override
  String toString() => message;
}

/// What someone with an invitation code sees before joining.
class TeamPreview {
  final String name;
  final String eventId;
  final bool isMember;

  const TeamPreview({required this.name, required this.eventId, required this.isMember});
}

/// Teams are read from Firestore and changed only by Cloud Functions
/// (functions/src/teams.ts), which check the code and the membership.
class TeamService {
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  TeamService(this._firestore, this._functions);

  CollectionReference<Map<String, dynamic>> get _teams => _firestore.collection('teams');

  /// The team [userId] belongs to at [eventId], live.
  Stream<Team?> watchTeamOfUser(String eventId, String userId) {
    return _teams
        .where('eventId', isEqualTo: eventId)
        .where('memberIds', arrayContains: userId)
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : Team.fromFirestore(s.docs.first));
  }

  Future<Map<String, dynamic>> _call(String name, Map<String, dynamic> data) async {
    try {
      final result = await _functions.httpsCallable(name).call<Object?>(data);
      return Map<String, dynamic>.from(result.data as Map);
    } on FirebaseFunctionsException catch (e) {
      switch (e.code) {
        case 'not-found':
          throw TeamException(e.message ?? 'Team nicht gefunden.', 'not-found');
        case 'failed-precondition':
          throw TeamException(e.message ?? 'Dieses Team gehört zu einem anderen Markt.', 'other-market');
        default:
          rethrow;
      }
    }
  }

  /// Gives the team a new code; the old one stops working, members stay.
  Future<void> renewCode(String teamId) => _call('renewTeamCode', {'teamId': teamId});

  Future<void> createTeam(String eventId, String teamName) =>
      _call('createTeam', {'eventId': eventId, 'name': teamName});

  /// What an invitation code leads to, before joining.
  Future<TeamPreview> previewByCode(String code) async {
    final data = await _call('previewTeam', {'code': code});
    return TeamPreview(
      name: data['name'] as String,
      eventId: data['eventId'] as String,
      isMember: data['isMember'] as bool,
    );
  }

  /// Joins the team with [code] and returns its name.
  Future<String> joinByCode(String code, String eventId) async {
    final data = await _call('joinTeam', {'code': code, 'eventId': eventId});
    return data['name'] as String;
  }

  /// Leaves the team; the last member leaving deletes it.
  Future<void> leave(String teamId) => _call('leaveTeam', {'teamId': teamId});

  /// Names and avatars only; email and age are never sent.
  Future<List<UserProfile>> fetchMembers(String teamId) async {
    final data = await _call('teamMembers', {'teamId': teamId});
    return [
      for (final member in data['members'] as List)
        UserProfile.fromFirestore(Map<String, dynamic>.from(member as Map), member['uid'] as String),
    ];
  }
}
