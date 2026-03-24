import '../../domain/entities/delivery_point_entity.dart';
import '../models/delivery_point_model.dart';

DeliveryPointEntity deliveryPointToEntity(DeliveryPointModel model) {
  return DeliveryPointEntity(
    id: model.id,
    routeId: model.routeId,
    customerName: model.customerName,
    address: model.address,
    status: model.status,
  );
}

