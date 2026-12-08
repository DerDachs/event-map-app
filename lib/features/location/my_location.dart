import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Why there is no position.
enum LocationProblem { serviceOff, denied, deniedForever }

class LocationUnavailable implements Exception {
  final LocationProblem problem;
  const LocationUnavailable(this.problem);
}

/// Asks for "while using the app" permission if needed. Throws
/// [LocationUnavailable] when location can't be used.
Future<void> ensureLocationPermission() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationUnavailable(LocationProblem.serviceOff);
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.deniedForever) {
    throw const LocationUnavailable(LocationProblem.deniedForever);
  }
  if (permission == LocationPermission.denied) throw const LocationUnavailable(LocationProblem.denied);
}

/// The device's position while someone listens – only in the foreground,
/// updated every 5 m. Used for walking to a stand and team sharing.
final myPositionProvider = StreamProvider.autoDispose<Position>((ref) async* {
  await ensureLocationPermission();
  final last = await Geolocator.getLastKnownPosition();
  if (last != null) yield last;
  yield* Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 5),
  );
});
