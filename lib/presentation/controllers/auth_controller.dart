import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/entities/user.dart';
import '../../data/models/user_model.dart';
import '../../core/utils/api_client.dart';

class AuthController extends GetxController {
  final LoginUseCase loginUseCase;

  AuthController(this.loginUseCase);

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final isLoggedIn = false.obs;
  final currentUser = Rxn<User>();
  final _storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    print('Following workflow: Check login status');
    
    // Check if user is already logged in following workflow
    final token = _storage.read('access_token');
    final userData = _storage.read('user_data');
    
    if (token != null && userData != null) {
      print('Found stored token and user data');
      try {
        // Verify token is still valid by making a test API call
        final response = await ApiClient().dio.get('/auth/me');
        currentUser.value = UserModel.fromJson(response.data);
        isLoggedIn.value = true;
        print('Token is valid, user is logged in');
      } catch (e) {
        print('Token is invalid, clearing stored data: $e');
        _storage.remove('access_token');
        _storage.remove('user_data');
        isLoggedIn.value = false;
        currentUser.value = null;
      }
    } else {
      print('No stored token found');
      isLoggedIn.value = false;
      currentUser.value = null;
    }
  }

  Future<void> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please enter username and password';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      print('Following workflow: Login process');
      print('Step 1: Authenticate user...');
      
      // Step 1: Authenticate user following workflow
      final response = await ApiClient().dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });
      
      print('Login response: ${response.data}');
      
      final loginData = response.data;
      final token = loginData['token'];
      final userData = loginData['user'];
      
      // Step 2: Store token and user data following workflow
      _storage.write('access_token', token);
      _storage.write('user_data', userData);
      
      // Step 3: Set current user
      currentUser.value = UserModel.fromJson(userData);
      isLoggedIn.value = true;
      
      print('Login successful, navigating to clock screen');
      Get.offAllNamed('/clock'); // Navigate to clock screen
    } catch (e) {
      print('Login error: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    print('Following workflow: Logout process');
    
    // Clear stored data following workflow
    _storage.remove('access_token');
    _storage.remove('user_data');
    
    isLoggedIn.value = false;
    currentUser.value = null;
    
    print('Logout successful, navigating to login screen');
    Get.offAllNamed('/login');
  }
} 