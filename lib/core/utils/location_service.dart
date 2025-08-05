import 'package:geolocator/geolocator.dart';

abstract class LocationService {
  Future<Position> getCurrentLocation();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Stream<Position> getPositionStream();
  double calculateDistance(double lat1, double lon1, double lat2, double lon2);
}

class LocationServiceImpl implements LocationService {
  @override
  Future<Position> getCurrentLocation() async {
    // First check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please enable GPS.');
    }

    // Get last known position first (faster)
    Position? lastKnownPosition;
    try {
      lastKnownPosition = await Geolocator.getLastKnownPosition();
    } catch (e) {
      // Ignore errors for last known position
    }

    // Try to get current position with high accuracy
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15), // Timeout after 15 seconds
      );
      
      // Validate position accuracy
      if (position.accuracy > 50) { // If accuracy is worse than 50 meters
        print('Warning: Low accuracy location detected (${position.accuracy}m)');
      }
      
      return position;
    } catch (e) {
      // If current position fails, try with lower accuracy
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
        return position;
      } catch (e2) {
        // If still fails, return last known position if available
        if (lastKnownPosition != null) {
          print('Using last known position due to current position failure');
          return lastKnownPosition;
        }
        throw Exception('Unable to get location: $e2');
      }
    }
  }

  @override
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  @override
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  @override
  Stream<Position> getPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Update every 5 meters for better precision
      timeLimit: Duration(seconds: 20), // Timeout for each position update
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  @override
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
} 