import '../repositories/location_repository.dart';
import '../entities/location.dart';

class GetUserLocationsUseCase {
  final LocationRepository repository;

  GetUserLocationsUseCase(this.repository);

  Future<List<Location>> execute() async {
    return await repository.getUserLocations();
  }
} 