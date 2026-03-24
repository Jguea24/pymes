import '../entities/tracking_entity.dart';
import '../entities/tracking_input_entity.dart';

abstract class TrackingRepository {
  Future<List<TrackingEntity>> listTracking({int? routeId});

  Future<TrackingEntity> createTracking(TrackingInputEntity input);
}

