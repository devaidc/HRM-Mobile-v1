class Location {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double proximityThreshold;
  final bool isActive;
  final String userId;

  Location({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.proximityThreshold,
    required this.isActive,
    required this.userId,
  });
} 