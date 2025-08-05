import 'package:get/get.dart';
import '../controllers/history_controller.dart';
import '../../domain/usecases/get_all_attendance_history_usecase.dart';
import '../../data/repositories_impl/attendance_repository_impl.dart';
import '../../data/datasources/attendance_remote_data_source.dart';
import '../../core/utils/api_client.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    // Core dependencies
    Get.lazyPut(() => ApiClient());
    
    // Data sources
    Get.lazyPut<AttendanceRemoteDataSource>(
      () => AttendanceRemoteDataSourceImpl(Get.find<ApiClient>()),
    );
    
    // Repositories
    Get.lazyPut<AttendanceRepositoryImpl>(
      () => AttendanceRepositoryImpl(Get.find<AttendanceRemoteDataSource>()),
    );
    
    // Use cases
    Get.lazyPut(() => GetAllAttendanceHistoryUseCase(Get.find<AttendanceRepositoryImpl>()));
    
    // Controllers
    Get.lazyPut(() => HistoryController(Get.find<GetAllAttendanceHistoryUseCase>()));
  }
} 