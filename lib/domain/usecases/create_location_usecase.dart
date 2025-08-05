import '../repositories/location_repository.dart';
import '../entities/location.dart';

class CreateLocationUseCase {
  final LocationRepository repository;

  CreateLocationUseCase(this.repository);

  Future<Location> execute(String name, double latitude, double longitude, double proximityThreshold) async {
    return await repository.createLocation(name, latitude, longitude, proximityThreshold);
  }
} 