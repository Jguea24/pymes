import '../entities/delivery_point_entity.dart';
import '../repositories/deliveries_repository.dart';

class ListDeliveryPointsUseCase {
  const ListDeliveryPointsUseCase(this._repository);

  final DeliveriesRepository _repository;

  Future<List<DeliveryPointEntity>> call({required String routeId}) {
    return _repository.getDeliveryPoints(routeId: routeId);
  }
}
