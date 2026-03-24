class TrackingEntity {
  const TrackingEntity({
    required this.id,
    required this.routeId,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    required this.syncedFromOffline,
  });

  final int id;
  final int routeId;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;
  final bool syncedFromOffline;
}

