import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Why the position could not be read.
enum LocationProblem {
  /// Location is turned off for the whole phone.
  serviceOff,

  /// Not allowed this time; asking again is possible.
  denied,

  /// Refused for good: only the phone's settings can allow it now.
  blocked,

  /// Allowed, but no position arrived.
  failed,
}

class LocationException implements Exception {
  const LocationException(this.problem);

  final LocationProblem problem;
}

/// Reads a rough position, enough for prayer times. It always ends, with a
/// position or a [LocationException], and never waits without a limit.
Future<Position> readPosition() async {
  final enabled = await Geolocator.isLocationServiceEnabled().timeout(
    const Duration(seconds: 5),
    onTimeout: () => true,
  );
  if (!enabled) throw const LocationException(LocationProblem.serviceOff);

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.denied) throw const LocationException(LocationProblem.denied);
  if (permission == LocationPermission.deniedForever) throw const LocationException(LocationProblem.blocked);

  const accuracy = LocationAccuracy.low;
  final attempts = [
    const LocationSettings(accuracy: accuracy, timeLimit: Duration(seconds: 20)),
    // Google's location service gives nothing when its "improve accuracy"
    // dialog is declined; the phone's own service still can.
    if (defaultTargetPlatform == TargetPlatform.android)
      AndroidSettings(accuracy: accuracy, timeLimit: const Duration(seconds: 15), forceLocationManager: true),
  ];
  for (final settings in attempts) {
    try {
      return await Geolocator.getCurrentPosition(locationSettings: settings);
    } catch (e) {
      debugPrint('location: ${e.runtimeType}');
    }
  }

  // Times hardly change within the distance travelled in a few hours.
  final older = await _lastKnown(const Duration(hours: 3));
  if (older != null) return older;
  throw const LocationException(LocationProblem.failed);
}

Future<Position?> _lastKnown(Duration maxAge) async {
  try {
    final last = await Geolocator.getLastKnownPosition().timeout(const Duration(seconds: 3));
    if (last == null || DateTime.now().difference(last.timestamp) > maxAge) return null;
    return last;
  } catch (_) {
    return null;
  }
}
