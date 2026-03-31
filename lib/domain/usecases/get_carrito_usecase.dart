import '../entities/carrito_entity.dart';
import '../repositories/carrito_repository.dart';

class GetCarritoUseCase {
  GetCarritoUseCase(this._repository);

  final CarritoRepository _repository;

  Future<CarritoEntity> call() {
    return _repository.getCarrito();
  }
}
