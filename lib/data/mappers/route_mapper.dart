import '../../domain/entities/route_entity.dart';
import '../models/route_model.dart';

RouteEntity routeToEntity(RouteModel model) {
  return RouteEntity(
    id: model.id,
    code: model.code,
    name: model.name,
    status: model.status,
    date: model.date,
    driverId: model.driverId,
  );
}
