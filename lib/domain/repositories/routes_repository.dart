import '../entities/route_entity.dart';

abstract class RoutesRepository {
  Future<List<RouteEntity>> getRoutes();

  Future<RouteEntity> createRoute({
    required String code,
    required String name,
  });

  Future<RouteEntity> updateRoute({
    required int id,
    required String code,
    required String name,
    required String status,
  });

  Future<void> deleteRoute(int id);
}

