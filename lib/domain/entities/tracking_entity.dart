class TrackingEntity {
  const TrackingEntity({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    required this.syncedFromOffline,
    this.driverId,
  });

  final String id;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;
  final bool syncedFromOffline;
  final String? driverId;
}
