import '../../core/utils/json_reader.dart';

class TrackingModel {
  const TrackingModel({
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

  factory TrackingModel.fromJson(Map<String, dynamic> json) {
    return TrackingModel(
      id: JsonReader.asInt(json, const ['id', 'pk']),
      routeId: JsonReader.asNestedId(json, const ['route', 'route_id']),
      latitude: JsonReader.asDouble(json, const ['latitude', 'lat']),
      longitude: JsonReader.asDouble(
        json,
        const ['longitude', 'lng', 'lon'],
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
