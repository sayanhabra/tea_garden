import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<bool> requestLocationPermission() async {
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled, cannot request permissions
      return false;
    }

    // Check current permission status
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.deniedForever) {
      // Permission denied forever, cannot request again
      return false;
    }

    if (permission == LocationPermission.denied) {
      // Request permission
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }
    }

    // Permission granted
    return true;
  }

  static Future<void> exitAppIfPermissionDenied() async {
    final hasPermission = await requestLocationPermission();
    if (!hasPermission) {
      // Exit the app after a short delay to show a message
      Future.delayed(const Duration(seconds: 2), () {
        SystemNavigator.pop(); // Exit the app
      });
    }
  }
}
