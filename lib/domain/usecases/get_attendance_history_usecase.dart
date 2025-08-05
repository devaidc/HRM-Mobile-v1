import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceHistoryUseCase {
  final AttendanceRepository attendanceRepository;

  GetAttendanceHistoryUseCase(this.attendanceRepository);

  Future<List<Attendance>> execute() async {
    return await attendanceRepository.getAttendanceHistory();
  }
} 