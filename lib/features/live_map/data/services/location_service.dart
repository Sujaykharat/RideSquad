import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final locationServiceProvider = Provider((ref) => LocationService());

class LocationService {
  /// Check and request location permissions including background
  Future<bool> checkPermissions() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }

    if (permission == LocationPermission.deniedForever) return false;
    
    // For background tracking on Android, we need the user to select "Allow all the time"
    // This is optional for foreground service but recommended for true background
    return true;
  }

  /// High-accuracy stream optimized for rider tracking with persistence
  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 0, // Set to 0 to capture every movement during testing
        intervalDuration: const Duration(seconds: 1),
        // This keeps the service alive and visible to the user
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationText: "RideSquad is tracking your group ride",
          notificationTitle: "Live Ride Active",
          enableWakeLock: true,
          setOngoing: true, // Prevents user from swiping it away
        ),
      ),
    );
  }
}
