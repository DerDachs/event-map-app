import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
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

/// Settings for team sharing. On iOS the position keeps coming in while the
/// app is in the background or the phone is locked (needs the "location"
/// background mode in Info.plist); iOS then shows its blue location indicator,
/// so sharing is never invisible. Elsewhere: foreground only.
LocationSettings sharingLocationSettings() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return AppleSettings(
      accuracy: LocationAccuracy.best,
      activityType: ActivityType.fitness,
      distanceFilter: 10,
      pauseLocationUpdatesAutomatically: false,
      showBackgroundLocationIndicator: true,
      allowBackgroundLocationUpdates: true,
    );
  }
  return const LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 10);
}

/// The device's position while it is shared with a team. Listening to this
/// provider is what keeps the background location running, so it is only
/// watched while sharing is switched on (see TeamLocationPublisher).
final sharePositionProvider = StreamProvider.autoDispose<Position>((ref) async* {
  await ensureLocationPermission();
  final last = await Geolocator.getLastKnownPosition();
  if (last != null) yield last;
  yield* Geolocator.getPositionStream(locationSettings: sharingLocationSettings());
});
