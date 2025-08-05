import 'package:get_storage/get_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final GetStorage storage;

  AuthRepositoryImpl(this.remoteDataSource, this.storage);

  @override
  Future<String> login(String username, String password) async {
    final result = await remoteDataSource.login(username, password);
    final token = result['token'];
    final userData = result['user'];
    
    // Save token
    await saveToken(token);
    
    // Save user data
    await storage.write('user_data', userData);
    
    return token;
  }

  @override
  Future<void> logout() async {
    await removeToken();
    await storage.remove('user_data');
  }

  @override
  Future<String?> getToken() async {
    return storage.read('access_token');
  }

  @override
  Future<void> saveToken(String token) async {
    await storage.write('access_token', token);
  }

  @override
  Future<void> removeToken() async {
    await storage.remove('access_token');
  }

  @override
  Future<User?> getCurrentUser() async {
    final userData = storage.read('user_data');
    if (userData != null) {
      return UserModel.fromJson(userData);
    }
    return null;
  }
} 