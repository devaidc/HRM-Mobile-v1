import '../entities/attendance.dart';

abstract class AttendanceRepository {
  Future<List<Attendance>> getAttendanceHistory();
  Future<List<Attendance>> getAllAttendanceHistory();
  Future<Attendance> clockIn(double latitude, double longitude);
  Future<Attendance> clockOut(double latitude, double longitude);
} 