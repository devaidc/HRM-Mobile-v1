import '../entities/location.dart';

abstract class LocationRepository {
  Future<List<Location>> getUserLocations();
  Future<Location> createLocation(String name, double latitude, double longitude, double proximityThreshold);
  Future<Location> updateLocation(String id, String name, double latitude, double longitude, double proximityThreshold);
  Future<void> toggleLocationStatus(String id);
  Future<void> deleteLocation(String id);
} 