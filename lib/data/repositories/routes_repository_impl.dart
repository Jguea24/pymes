import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/routes_repository.dart';
import '../datasources/routes_remote_ds.dart';
import '../mappers/route_mapper.dart';

class RoutesRepositoryImpl implements RoutesRepository {
  RoutesRepositoryImpl(this._remoteDataSource);

  final RoutesRemoteDataSource _remoteDataSource;

  @override
  Future<List<RouteEntity>> getRoutes() async {
    final routes = await _remoteDataSource.getRoutes();
    return routes.map(routeToEntity).toList();
  }

  @override
  Future<RouteEntity> createRoute({
    required String driverId,
    required String date,
    required String status,
    required List<String> pedidoIds,
  }) async {
    final route = await _remoteDataSource.createRoute(
      driverId: driverId,
      date: date,
      status: status,
      pedidoIds: pedidoIds,
    );
    return routeToEntity(route);
  }

  @override
  Future<RouteEntity> updateRoute({
    required String id,
    required String status,
    required String date,
  }) async {
    final route = await _remoteDataSource.updateRoute(
      id: id,
      status: status,
      date: date,
    );
    return routeToEntity(route);
  }

  @override
  Future<void> deleteRoute(String id) {
    return _remoteDataSource.deleteRoute(id);
  }

  @override
  Future<void> assignDriver({
    required String routeId,
    required String driverId,
  }) {
    return _remoteDataSource.assignDriver(
      routeId: routeId,
      driverId: driverId,
    );
  }

  @override
  Future<void> startRoute(String routeId) {
    return _remoteDataSource.startRoute(routeId);
  }

  @override
  Future<void> completeRoute(String routeId) {
    return _remoteDataSource.completeRoute(routeId);
  }

  @override
  Future<void> optimizeRoute(String routeId) {
    return _remoteDataSource.optimizeRoute(routeId);
  }
}
