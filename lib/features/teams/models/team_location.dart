import 'package:cloud_firestore/cloud_firestore.dart';

/// A team member's shared position (teams/{teamId}/locations/{uid}).
class TeamLocation {
  final String uid;
  final String name;
  final String? avatar;
  final double latitude;
  final double longitude;
  final DateTime updatedAt;
  final DateTime sharingUntil;

  const TeamLocation({
    required this.uid,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
    required this.sharingUntil,
    this.avatar,
  });

  /// Shown on the map: sharing not ended and seen in the last 15 minutes.
  bool isLive(DateTime now) => now.isBefore(sharingUntil) && now.difference(updatedAt).inMinutes < 15;

  static TeamLocation? fromMap(String uid, Map<String, dynamic> m) {
    final lat = (m['lat'] as num?)?.toDouble(), lng = (m['lng'] as num?)?.toDouble();
    final updated = (m['updatedAt'] as Timestamp?)?.toDate();
    final until = (m['sharingUntil'] as Timestamp?)?.toDate();
    if (lat == null || lng == null || updated == null || until == null) return null;
    return TeamLocation(
      uid: uid,
      name: m['name'] as String? ?? '',
      avatar: m['avatar'] as String?,
      latitude: lat,
      longitude: lng,
      updatedAt: updated,
      sharingUntil: until,
    );
  }
}
