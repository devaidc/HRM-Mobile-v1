import 'package:dio/dio.dart';
import '../models/location_model.dart';
import '../../core/utils/api_client.dart';

abstract class LocationRemoteDataSource {
  Future<List<LocationModel>> getUserLocations();
  Future<LocationModel> createLocation(String name, double latitude, double longitude, double proximityThreshold);
  Future<LocationModel> updateLocation(String id, String name, double latitude, double longitude, double proximityThreshold);
  Future<void> toggleLocationStatus(String id);
  Future<void> deleteLocation(String id);
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final ApiClient apiClient;

  LocationRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<LocationModel>> getUserLocations() async {
    try {
      print('Following workflow: Get user locations');
      final response = await apiClient.dio.get('/locations');
      final List<dynamic> data = response.data;
      print('User locations response: ${response.data}');
      return data.map((json) => LocationModel.fromJson(json)).toList();
    } on DioException catch (e) {
      print('Get locations API error: ${e.message}');
      print('Error type: ${e.type}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');
      
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Forbidden: Access denied');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }
      
      throw Exception(e.response?.data['message'] ?? 'Failed to fetch locations: ${e.message}');
    }
  }

  @override
  Future<LocationModel> createLocation(String name, double latitude, double longitude, double proximityThreshold) async {
    try {
      print('Following workflow: Create location');
      print('Data: name=$name, lat=$latitude, lng=$longitude, threshold=$proximityThreshold');
      
      final response = await apiClient.dio.post('/locations', data: {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'proximityThreshold': proximityThreshold,
      });

      print('Create location response: ${response.data}');
      return LocationModel.fromJson(response.data);
    } on DioException catch (e) {
      print('Create location API error: ${e.message}');
      print('Error type: ${e.type}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');
      
      if (e.response?.statusCode == 400) {
        throw Exception('Invalid request: ${e.response?.data['message'] ?? 'Bad request'}');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 422) {
        throw Exception('Validation error: ${e.response?.data['message'] ?? 'Invalid data'}');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }
      
      throw Exception(e.response?.data['message'] ?? 'Failed to create location: ${e.message}');
    }
  }

  @override
  Future<LocationModel> updateLocation(String id, String name, double latitude, double longitude, double proximityThreshold) async {
    try {
      print('Following workflow: Update location $id');
      
      final response = await apiClient.dio.put('/locations/$id', data: {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'proximityThreshold': proximityThreshold,
      });

      print('Update location response: ${response.data}');
      return LocationModel.fromJson(response.data);
    } on DioException catch (e) {
      print('Update location API error: ${e.message}');
      
      if (e.response?.statusCode == 400) {
        throw Exception('Invalid request: ${e.response?.data['message'] ?? 'Bad request'}');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 404) {
        throw Exception('Location not found');
      } else if (e.response?.statusCode == 422) {
        throw Exception('Validation error: ${e.response?.data['message'] ?? 'Invalid data'}');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }
      
      throw Exception(e.response?.data['message'] ?? 'Failed to update location: ${e.message}');
    }
  }

  @override
  Future<void> toggleLocationStatus(String id) async {
    try {
      print('Following workflow: Toggle location status $id');
      
      await apiClient.dio.patch('/locations/$id/toggle');
      print('Toggle location status successful');
    } on DioException catch (e) {
      print('Toggle location status API error: ${e.message}');
      
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 404) {
        throw Exception('Location not found');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }
      
      throw Exception(e.response?.data['message'] ?? 'Failed to toggle location status: ${e.message}');
    }
  }

  @override
  Future<void> deleteLocation(String id) async {
    try {
      print('Following workflow: Delete location $id');
      
      await apiClient.dio.delete('/locations/$id');
      print('Delete location successful');
    } on DioException catch (e) {
      print('Delete location API error: ${e.message}');
      
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 404) {
        throw Exception('Location not found');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }
      
      throw Exception(e.response?.data['message'] ?? 'Failed to delete location: ${e.message}');
    }
  }
} 