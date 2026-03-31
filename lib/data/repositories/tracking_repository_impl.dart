import '../../domain/entities/tracking_entity.dart';
import '../../domain/entities/tracking_input_entity.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/tracking_remote_ds.dart';
import '../mappers/tracking_mapper.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  TrackingRepositoryImpl(this._remoteDataSource);

  final TrackingRemoteDataSource _remoteDataSource;

  @override
  Future<List<TrackingEntity>> listTracking({String? driverId}) async {
    final tracking = await _remoteDataSource.listTracking(driverId: driverId);
    return tracking.map(trackingToEntity).toList();
  }

  @override
  Future<TrackingEntity> createTracking(TrackingInputEntity input) async {
    final tracking = await _remoteDataSource.createTracking(input);
    return trackingToEntity(tracking);
  }
}
