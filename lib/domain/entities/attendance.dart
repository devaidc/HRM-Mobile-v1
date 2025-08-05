class Attendance {
  final String id;
  final String type; // "in" or "out"
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final String? userId;

  Attendance({
    required this.id,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.userId,
  });
} 