class TrackingInputEntity {
  const TrackingInputEntity({
    required this.routeId,
    required this.latitude,
    required this.longitude,
    this.offlineId,
    this.syncedFromOffline = false,
    this.deviceRecordedAt,
  });

  final int routeId;
  final double latitude;
  final double longitude;
  final String? offlineId;
  final bool syncedFromOffline;
  final DateTime? deviceRecordedAt;

  Map<String, dynamic> toJson() {
    return {
      'route': routeId,
      'latitude': latitude,
      'longitude': longitude,
      'offline_id': offlineId,
      'synced_from_offline': syncedFromOffline,
      'device_recorded_at': deviceRecordedAt?.toIso8601String(),
    };
  }
}

