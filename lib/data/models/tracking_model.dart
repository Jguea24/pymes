import '../../core/utils/json_reader.dart';

class TrackingModel {
  const TrackingModel({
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

  factory TrackingModel.fromJson(Map<String, dynamic> json) {
    return TrackingModel(
      id: JsonReader.asStringId(json, const ['uuid', 'id', 'pk']),
      driverId: JsonReader.asStringId(
        json,
        const ['repartidor', 'repartidor_id', 'driver', 'driver_id'],
        fallback: '',
      ),
      latitude: JsonReader.asDouble(json, const ['latitud', 'latitude', 'lat']),
      longitude: JsonReader.asDouble(
        json,
        const ['longitud', 'longitude', 'lng', 'lon'],
      ),
      recordedAt: JsonReader.asDateTime(
        json,
        const ['recorded_at', 'device_recorded_at', 'created_at', 'timestamp'],
      ),
      syncedFromOffline: JsonReader.asBool(
        json,
        const ['synced_from_offline', 'is_synced'],
      ),
    );
  }
}
