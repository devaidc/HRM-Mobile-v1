import 'package:dio/dio.dart';
import '../../core/utils/api_client.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(String username, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await apiClient.dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });

      return {
        'token': response.data['token'],
        'user': response.data['user'],
      };
    } on DioException catch (e) {
      print(e);
      throw Exception(e.response?.data['message'] ?? 'Login failed');
    }
  }
} 