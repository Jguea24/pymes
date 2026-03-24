import '../entities/route_entity.dart';
import '../repositories/routes_repository.dart';

class GetRoutesUseCase {
  const GetRoutesUseCase(this._repository);

  final RoutesRepository _repository;

  Future<List<RouteEntity>> call() {
    return _repository.getRoutes();
  }
}

