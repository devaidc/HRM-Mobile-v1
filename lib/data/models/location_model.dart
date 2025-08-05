import '../../domain/entities/location.dart';

class LocationModel extends Location {
  LocationModel({
    required super.id,
    required super.name,
    required super.latitude,
    required super.longitude,
    required super.proximityThreshold,
    required super.isActive,
    required super.userId,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'].toString(),
      name: json['name'],
      latitude: (json['latitude'] is int) ? (json['latitude'] as int).toDouble() : json['latitude'].toDouble(),
      longitude: (json['longitude'] is int) ? (json['longitude'] as int).toDouble() : json['longitude'].toDouble(),
      proximityThreshold: (json['proximityThreshold'] is int) ? (json['proximityThreshold'] as int).toDouble() : json['proximityThreshold'].toDouble(),
      isActive: json['isActive'] ?? true,
      userId: json['userId'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'proximityThreshold': proximityThreshold,
      'isActive': isActive,
      'userId': userId,
    };
  }
} 