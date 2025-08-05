import '../../domain/entities/attendance.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_data_source.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;

  AttendanceRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Attendance>> getAttendanceHistory() async {
    return await remoteDataSource.getAttendanceHistory();
  }

  @override
  Future<List<Attendance>> getAllAttendanceHistory() async {
    return await remoteDataSource.getAllAttendanceHistory();
  }

  @override
  Future<Attendance> clockIn(double latitude, double longitude) async {
    return await remoteDataSource.clockIn(latitude, longitude);
  }

  @override
  Future<Attendance> clockOut(double latitude, double longitude) async {
    return await remoteDataSource.clockOut(latitude, longitude);
  }
} 