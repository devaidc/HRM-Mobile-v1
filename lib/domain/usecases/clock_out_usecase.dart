import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

class ClockOutUseCase {
  final AttendanceRepository attendanceRepository;

  ClockOutUseCase(this.attendanceRepository);

  Future<Attendance> execute(double latitude, double longitude) async {
    return await attendanceRepository.clockOut(latitude, longitude);
  }
} 