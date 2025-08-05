import '../../domain/repositories/location_repository.dart';
import '../../domain/entities/location.dart';
import '../datasources/location_remote_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource remoteDataSource;

  LocationRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Location>> getUserLocations() async {
    final locations = await remoteDataSource.getUserLocations();
    return locations;
  }

  @override
  Future<Location> createLocation(String name, double latitude, double longitude, double proximityThreshold) async {
    final location = await remoteDataSource.createLocation(name, latitude, longitude, proximityThreshold);
    return location;
  }

  @override
  Future<Location> updateLocation(String id, String name, double latitude, double longitude, double proximityThreshold) async {
    final location = await remoteDataSource.updateLocation(id, name, latitude, longitude, proximityThreshold);
    return location;
  }

  @override
  Future<void> toggleLocationStatus(String id) async {
    await remoteDataSource.toggleLocationStatus(id);
  }

  @override
  Future<void> deleteLocation(String id) async {
    await remoteDataSource.deleteLocation(id);
  }
} 