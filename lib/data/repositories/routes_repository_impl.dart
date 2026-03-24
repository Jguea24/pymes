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
    required String code,
    required String name,
  }) async {
    final route = await _remoteDataSource.createRoute(code: code, name: name);
    return routeToEntity(route);
  }

  @override
  Future<RouteEntity> updateRoute({
    required int id,
    required String code,
    required String name,
    required String status,
  }) async {
    final route = await _remoteDataSource.updateRoute(
      id: id,
      code: code,
      name: name,
      status: status,
    );
    return routeToEntity(route);
  }

  @override
  Future<void> deleteRoute(int id) {
    return _remoteDataSource.deleteRoute(id);
  }
}

