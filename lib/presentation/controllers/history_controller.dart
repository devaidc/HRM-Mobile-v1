import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/usecases/get_all_attendance_history_usecase.dart';

class HistoryController extends GetxController {
  final GetAllAttendanceHistoryUseCase getAllAttendanceHistoryUseCase;

  HistoryController(this.getAllAttendanceHistoryUseCase);

  final isLoading = false.obs;
  final attendanceList = <Attendance>[].obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAttendanceHistory();
  }

  Future<void> loadAttendanceHistory() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      print('Loading all attendance history...');
      final history = await getAllAttendanceHistoryUseCase.execute();
      attendanceList.value = history;
      print('Loaded ${history.length} attendance records');
      
    } catch (e) {
      print('History loading error: $e');
      errorMessage.value = 'Failed to load attendance history: $e';
      
      Get.snackbar(
        '❌ History Error',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void refreshHistory() {
    loadAttendanceHistory();
  }

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String getTypeText(String type) {
    return type == 'in' ? 'Clock In' : 'Clock Out';
  }
} 