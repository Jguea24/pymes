import '../entities/delivery_point_entity.dart';
import '../entities/delivery_proof_input_entity.dart';

abstract class DeliveriesRepository {
  Future<List<DeliveryPointEntity>> getDeliveryPoints({required int routeId});

  Future<void> updateDeliveryStatus({
    required int deliveryPointId,
    required String status,
  });

  Future<void> uploadDeliveryProof(DeliveryProofInputEntity input);
}

