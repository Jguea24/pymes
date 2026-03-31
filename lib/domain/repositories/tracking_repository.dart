import '../entities/tracking_entity.dart';
import '../entities/tracking_input_entity.dart';

abstract class TrackingRepository {
  Future<List<TrackingEntity>> listTracking({String? driverId});

  Future<TrackingEntity> createTracking(TrackingInputEntity input);
}
