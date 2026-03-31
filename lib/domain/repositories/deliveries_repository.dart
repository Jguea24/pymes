import '../entities/delivery_point_entity.dart';
import '../entities/delivery_proof_input_entity.dart';

abstract class DeliveriesRepository {
  Future<List<DeliveryPointEntity>> getDeliveryPoints({required String routeId});

  Future<void> updateDeliveryStatus({
    required String deliveryPointId,
    required String status,
  });

  Future<void> uploadDeliveryProof(DeliveryProofInputEntity input);
}
