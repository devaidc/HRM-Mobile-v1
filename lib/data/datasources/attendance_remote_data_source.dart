import 'package:dio/dio.dart';
import '../models/attendance_model.dart';
import '../../core/utils/api_client.dart';

abstract class AttendanceRemoteDataSource {
  Future<List<AttendanceModel>> getAttendanceHistory();
  Future<List<AttendanceModel>> getAllAttendanceHistory();
  Future<AttendanceModel> clockIn(double latitude, double longitude);
  Future<AttendanceModel> clockOut(double latitude, double longitude);
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final ApiClient apiClient;

  AttendanceRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<AttendanceModel>> getAttendanceHistory() async {
    try {
      print('Following workflow: Get attendance history');
      print('Step 1: Get today\'s attendance...');

      // Step 1: Get today's attendance following workflow
      final response = await apiClient.dio.get('/attendance/today');
      final List<dynamic> data = response.data;
      print('Today\'s attendance response: ${response.data}');
      return data.map((json) => AttendanceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      print('Attendance history API error: ${e.message}');
      print('Error type: ${e.type}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');

      // Handle specific API errors
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Forbidden: Access denied');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }

      throw Exception(
        e.response?.data['message'] ??
            'Failed to fetch attendance history: ${e.message}',
      );
    }
  }

  @override
  Future<List<AttendanceModel>> getAllAttendanceHistory() async {
    try {
      print('Following workflow: Get all attendance history');
      print('Step 1: Get all attendance records...');

      // Step 1: Get all attendance following workflow
      final response = await apiClient.dio.get('/attendance');
      final List<dynamic> data = response.data;
      print('All attendance response: ${response.data}');
      return data.map((json) => AttendanceModel.fromJson(json)).toList();
    } on DioException catch (e) {
      print('All attendance history API error: ${e.message}');
      print('Error type: ${e.type}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');

      // Handle specific API errors
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Forbidden: Access denied');
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }

      throw Exception(
        e.response?.data['message'] ??
            'Failed to fetch all attendance history: ${e.message}',
      );
    }
  }

  @override
  Future<AttendanceModel> clockIn(double latitude, double longitude) async {
    try {
      print('Following workflow: Clock In process');
      print('Step 1: Check proximity to office...');

      // Step 1: Check proximity following workflow
      final proximityResponse = await apiClient.dio.post(
        '/attendance/proximity',
        data: {'latitude': latitude, 'longitude': longitude},
      );

      print('Proximity check response: ${proximityResponse.data}');

      // final proximityData = proximityResponse.data;
      // if (proximityData['isWithinThreshold'] != true) {
      //   throw Exception(
      //     'You must be within ${proximityData['location']?['proximityThreshold'] ?? 100}m of the office to clock in',
      //   );
      // }

      print('Step 2: Clock in at location...');

      // Step 2: Clock in following workflow
      final response = await apiClient.dio.post(
        '/attendance',
        data: {'type': 'in', 'latitude': latitude, 'longitude': longitude},
      );

      print('Clock in API response: ${response.data}');
      return AttendanceModel.fromJson(response.data);
    } on DioException catch (e) {
      print('Clock in API error: ${e.message}');
      print('Error type: ${e.type}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');

      // Handle specific API errors
      if (e.response?.statusCode == 400) {
        throw Exception(
          'Invalid request: ${e.response?.data['message'] ?? 'Bad request'}',
        );
      } else if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Forbidden: You are not allowed to clock in');
      } else if (e.response?.statusCode == 409) {
        throw Exception('Already clocked in today');
      } else if (e.response?.statusCode == 422) {
        throw Exception(
          'Validation error: ${e.response?.data['message'] ?? 'Invalid data'}',
        );
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }

      throw Exception(
        e.response?.data['message'] ?? 'Clock in failed: ${e.message}',
      );
    }
  }

  @override
  Future<AttendanceModel> clockOut(double latitude, double longitude) async {
    try {
      print('Sending clock out request to API...');
      print('Data: type=out, lat=$latitude, lng=$longitude');

      final response = await apiClient.dio.post(
        '/attendance',
        data: {'type': 'out', 'latitude': latitude, 'longitude': longitude},
      );

      print('Clock out API response: ${response.data}');
      return AttendanceModel.fromJson(response.data);
    } on DioException catch (e) {
      print('Clock out API error: ${e.message}');
      print('Error type: ${e.type}');
      print('Response status: ${e.response?.statusCode}');
      print('Response data: ${e.response?.data}');

      // Handle specific API errors
      if (e.response?.statusCode == 400) {
        throw Exception(
          'Invalid request: ${e.response?.data['message'] ?? 'Bad request'}',
        );
      } else if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Forbidden: You are not allowed to clock out');
      } else if (e.response?.statusCode == 409) {
        throw Exception('Already clocked out today');
      } else if (e.response?.statusCode == 422) {
        throw Exception(
          'Validation error: ${e.response?.data['message'] ?? 'Invalid data'}',
        );
      } else if (e.response?.statusCode == 500) {
        throw Exception('Server error: Please try again later');
      }

      throw Exception(
        e.response?.data['message'] ?? 'Clock out failed: ${e.message}',
      );
    }
  }
}
