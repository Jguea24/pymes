import '../entities/carrito_entity.dart';
import '../repositories/carrito_repository.dart';

class QuitarCarritoUseCase {
  QuitarCarritoUseCase(this._repository);

  final CarritoRepository _repository;

  Future<CarritoEntity> call({
    required String productoId,
    required int cantidad,
  }) {
    return _repository.quitarProducto(
      productoId: productoId,
      cantidad: cantidad,
    );
  }
}
