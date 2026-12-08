import 'dart:math' as math;

const _earthRadius = 6371000.0;

double _rad(double deg) => deg * math.pi / 180;

/// Distance in metres between two coordinates (haversine).
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  final dLat = _rad(lat2 - lat1), dLng = _rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadius * math.asin(math.min(1, math.sqrt(a)));
}

/// Compass bearing from the first to the second point, 0–360°, clockwise from north.
double bearingDegrees(double lat1, double lng1, double lat2, double lng2) {
  final y = math.sin(_rad(lng2 - lng1)) * math.cos(_rad(lat2));
  final x = math.cos(_rad(lat1)) * math.sin(_rad(lat2)) -
      math.sin(_rad(lat1)) * math.cos(_rad(lat2)) * math.cos(_rad(lng2 - lng1));
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

/// One of eight compass directions for [bearing]: 0 = north, 1 = north-east, … 7 = north-west.
int compassIndex(double bearing) => ((bearing % 360) / 45).round() % 8;

/// "12 m", "140 m", "1,2 km" – rounded like a walking app: 5-m steps below
/// 100 m, 10-m steps below 1 km.
String formatDistance(double meters, {String decimalSeparator = ','}) {
  if (meters < 10) return '${meters.round()} m';
  if (meters < 100) return '${(meters / 5).round() * 5} m';
  if (meters < 1000) return '${(meters / 10).round() * 10} m';
  return '${(meters / 1000).toStringAsFixed(1).replaceAll('.', decimalSeparator)} km';
}

/// Close enough to stop guiding: GPS in a crowd is rarely better than this.
const arrivalMeters = 15.0;
