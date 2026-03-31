import '../entities/route_entity.dart';

abstract class RoutesRepository {
  Future<List<RouteEntity>> getRoutes();

  Future<RouteEntity> createRoute({
    required String driverId,
    required String date,
    required String status,
    required List<String> pedidoIds,
  });

  Future<RouteEntity> updateRoute({
    required String id,
    required String status,
    required String date,
  });

  Future<void> deleteRoute(String id);

  Future<void> assignDriver({
    required String routeId,
    required String driverId,
  });

  Future<void> startRoute(String routeId);

  Future<void> completeRoute(String routeId);

  Future<void> optimizeRoute(String routeId);
}
