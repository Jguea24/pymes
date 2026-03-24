import '../../domain/entities/tracking_entity.dart';
import '../models/tracking_model.dart';

TrackingEntity trackingToEntity(TrackingModel model) {
  return TrackingEntity(
    id: model.id,
    routeId: model.routeId,
    latitude: model.latitude,
    longitude: model.longitude,
    recordedAt: model.recordedAt,
    syncedFromOffline: model.syncedFromOffline,
  );
}

