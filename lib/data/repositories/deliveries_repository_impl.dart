import '../../domain/entities/delivery_point_entity.dart';
import '../../domain/entities/delivery_proof_input_entity.dart';
import '../../domain/repositories/deliveries_repository.dart';
import '../datasources/deliveries_remote_ds.dart';
import '../mappers/delivery_point_mapper.dart';

class DeliveriesRepositoryImpl implements DeliveriesRepository {
  DeliveriesRepositoryImpl(this._remoteDataSource);

  final DeliveriesRemoteDataSource _remoteDataSource;

  @override
  Future<List<DeliveryPointEntity>> getDeliveryPoints({required String routeId}) async {
    final points = await _remoteDataSource.getDeliveryPoints(routeId: routeId);
    return points.map(deliveryPointToEntity).toList();
  }

  @override
  Future<void> updateDeliveryStatus({
    required String deliveryPointId,
    required String status,
  }) {
    return _remoteDataSource.updateStatus(
      deliveryPointId: deliveryPointId,
      status: status,
    );
  }

  @override
  Future<void> uploadDeliveryProof(DeliveryProofInputEntity input) {
    return _remoteDataSource.uploadDeliveryProof(
      deliveryPointId: input.deliveryPointId,
      status: input.status,
      imagePath: input.imagePath,
      signaturePath: input.signaturePath,
      offlineId: input.offlineId,
      syncedFromOffline: input.syncedFromOffline,
      deviceRecordedAt: input.deviceRecordedAt,
    );
  }
}
