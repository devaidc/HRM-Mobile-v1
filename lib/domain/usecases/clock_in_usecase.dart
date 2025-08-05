import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class ClockInUseCase {
  final AttendanceRepository attendanceRepository;

  ClockInUseCase(this.attendanceRepository);

  Future<Attendance> execute(double latitude, double longitude) async {
    return await attendanceRepository.clockIn(latitude, longitude);
  }
} 