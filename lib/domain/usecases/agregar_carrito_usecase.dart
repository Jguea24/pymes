import '../entities/carrito_entity.dart';
import '../repositories/carrito_repository.dart';

class AgregarCarritoUseCase {
  AgregarCarritoUseCase(this._repository);

  final CarritoRepository _repository;

  Future<CarritoEntity> call({
    required String productoId,
    required int cantidad,
  }) {
    return _repository.agregarProducto(
      productoId: productoId,
      cantidad: cantidad,
    );
  }
}
