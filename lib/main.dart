import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/utils/api_client.dart';
import 'routes/app_routes.dart';
import 'presentation/controllers/auth_controller.dart';
import 'domain/usecases/login_usecase.dart';
import 'data/repositories_impl/auth_repository_impl.dart';
import 'data/datasources/auth_remote_data_source.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize GetStorage
  await GetStorage.init();
  
  // Initialize API Client
  ApiClient().initialize();
  
  // Initialize Auth Controller
  _initializeAuthController();
  
  runApp(const MyApp());
}

void _initializeAuthController() {
  // Core dependencies
  Get.put(ApiClient());
  Get.put(GetStorage());
  
  // Data sources
  Get.put<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(Get.find<ApiClient>()),
  );
  
  // Repositories
  Get.put<AuthRepositoryImpl>(
    AuthRepositoryImpl(Get.find<AuthRemoteDataSource>(), Get.find<GetStorage>()),
  );
  
  // Use cases
  Get.put(LoginUseCase(Get.find<AuthRepositoryImpl>()));
  
  // Controllers
  Get.put(AuthController(Get.find<LoginUseCase>()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Attendance System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6B46C1), // Purple theme
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6B46C1),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
