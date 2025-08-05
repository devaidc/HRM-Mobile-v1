import '../../domain/entities/attendance.dart';

class AttendanceModel extends Attendance {
  AttendanceModel({
    required super.id,
    required super.type,
    required super.latitude,
    required super.longitude,
    required super.timestamp,
    super.userId,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    print('Parsing attendance JSON: $json');
    
    try {
      return AttendanceModel(
        id: json['id'].toString(), // Convert to string to handle both int and string IDs
        type: json['type'].toString(),
        latitude: (json['latitude'] is int) ? (json['latitude'] as int).toDouble() : json['latitude'].toDouble(),
        longitude: (json['longitude'] is int) ? (json['longitude'] as int).toDouble() : json['longitude'].toDouble(),
        timestamp: DateTime.parse(json['timestamp'].toString()),
        userId: json['user_id']?.toString(), // Convert to string to handle both int and string user IDs
      );
    } catch (e) {
      print('Error parsing attendance JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'timestamp': timestamp.toIso8601String(),
      'user_id': userId,
    };
  }
} 