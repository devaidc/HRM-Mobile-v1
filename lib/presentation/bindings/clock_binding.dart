import 'package:get/get.dart';
import '../controllers/clock_controller.dart';
import '../controllers/auth_controller.dart';
import '../../domain/usecases/clock_in_usecase.dart';
import '../../domain/usecases/clock_out_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../data/repositories_impl/attendance_repository_impl.dart';
import '../../data/repositories_impl/auth_repository_impl.dart';
import '../../data/datasources/attendance_remote_data_source.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../core/utils/api_client.dart';
import '../../core/utils/location_service.dart';

class ClockBinding extends Bindings {
  @override
  void dependencies() {
    // Core dependencies
    Get.lazyPut(() => ApiClient());
    Get.lazyPut<LocationService>(() => LocationServiceImpl());
    
    // Data sources
    Get.lazyPut<AttendanceRemoteDataSource>(
      () => AttendanceRemoteDataSourceImpl(Get.find<ApiClient>()),
    );
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(Get.find<ApiClient>()),
    );
    
    // Repositories
    Get.lazyPut<AttendanceRepositoryImpl>(
      () => AttendanceRepositoryImpl(Get.find<AttendanceRemoteDataSource>()),
    );
    Get.lazyPut<AuthRepositoryImpl>(
      () => AuthRepositoryImpl(Get.find<AuthRemoteDataSource>(), Get.find()),
    );
    
    // Use cases
    Get.lazyPut(() => ClockInUseCase(Get.find<AttendanceRepositoryImpl>()));
    Get.lazyPut(() => ClockOutUseCase(Get.find<AttendanceRepositoryImpl>()));
    Get.lazyPut(() => LoginUseCase(Get.find<AuthRepositoryImpl>()));
    
    // Controllers
    Get.lazyPut(() => ClockController(
      Get.find<ClockInUseCase>(),
      Get.find<ClockOutUseCase>(),
      Get.find<LocationService>(),
    ));
    
    // Make sure AuthController is available
    if (!Get.isRegistered<AuthController>()) {
      Get.put(AuthController(Get.find<LoginUseCase>()));
    }
  }
} 