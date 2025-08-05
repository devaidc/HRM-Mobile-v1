import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class GetAllAttendanceHistoryUseCase {
  final AttendanceRepository attendanceRepository;

  GetAllAttendanceHistoryUseCase(this.attendanceRepository);

  Future<List<Attendance>> execute() async {
    return await attendanceRepository.getAllAttendanceHistory();
  }
}
