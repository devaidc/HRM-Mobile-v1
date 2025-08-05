import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio _dio;
  final _storage = GetStorage();

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: 'http://10.0.4.9:3000', // Following workflow: baseUrl for API
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add authorization interceptor following workflow security patterns
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _storage.read('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        print('API Request: ${options.method} ${options.path}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('API Response: ${response.statusCode} ${response.requestOptions.path}');
        handler.next(response);
      },
      onError: (error, handler) {
        print('API Error: ${error.response?.statusCode} ${error.requestOptions.path}');
        if (error.response?.statusCode == 401) {
          // Token expired or invalid, redirect to login following workflow
          _storage.remove('access_token');
          _storage.remove('user_data');
          // Navigate to login page
          Get.offAllNamed('/login');
        }
        handler.next(error);
      },
    ));
  }

  Dio get dio => _dio;
} 