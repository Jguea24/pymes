class TrackingInputEntity {
  const TrackingInputEntity({
    required this.driverId,
    required this.latitude,
    required this.longitude,
    this.offlineId,
    this.syncedFromOffline = false,
    this.deviceRecordedAt,
  });

  final String driverId;
  final double latitude;
  final double longitude;
  final String? offlineId;
  final bool syncedFromOffline;
  final DateTime? deviceRecordedAt;

  TrackingInputEntity copyWith({
    String? driverId,
    double? latitude,
    double? longitude,
    String? offlineId,
    bool? syncedFromOffline,
    DateTime? deviceRecordedAt,
  }) {
    return TrackingInputEntity(
      driverId: driverId ?? this.driverId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      offlineId: offlineId ?? this.offlineId,
      syncedFromOffline: syncedFromOffline ?? this.syncedFromOffline,
      deviceRecordedAt: deviceRecordedAt ?? this.deviceRecordedAt,
    );
  }

  factory TrackingInputEntity.fromJson(Map<String, dynamic> json) {
    return TrackingInputEntity(
      driverId: (json['repartidor_id'] ?? json['repartidor'] ?? '').toString(),
      latitude: (json['latitud'] as num?)?.toDouble() ??
          (json['latitude'] as num?)?.toDouble() ??
          0,
      longitude: (json['longitud'] as num?)?.toDouble() ??
          (json['longitude'] as num?)?.toDouble() ??
          0,
      offlineId: json['offline_id']?.toString(),
      syncedFromOffline: json['synced_from_offline'] == true,
      deviceRecordedAt: DateTime.tryParse(
        json['device_recorded_at']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (driverId.isNotEmpty) 'repartidor_id': driverId,
      'latitud': latitude,
      'longitud': longitude,
      'offline_id': offlineId,
      'synced_from_offline': syncedFromOffline,
      'device_recorded_at': deviceRecordedAt?.toIso8601String(),
    };
  }
}
