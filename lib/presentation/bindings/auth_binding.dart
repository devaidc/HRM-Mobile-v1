import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../controllers/auth_controller.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../data/repositories_impl/auth_repository_impl.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../core/utils/api_client.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Core dependencies
    Get.lazyPut(() => ApiClient());
    Get.lazyPut(() => GetStorage());
    
    // Data sources
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(Get.find<ApiClient>()),
    );
    
    // Repositories
    Get.lazyPut<AuthRepositoryImpl>(
      () => AuthRepositoryImpl(Get.find<AuthRemoteDataSource>(), Get.find<GetStorage>()),
    );
    
    // Use cases
    Get.lazyPut(() => LoginUseCase(Get.find<AuthRepositoryImpl>()));
    
    // Controllers
    Get.lazyPut(() => AuthController(Get.find<LoginUseCase>()));
  }
} 