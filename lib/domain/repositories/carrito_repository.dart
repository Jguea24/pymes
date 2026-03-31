import '../entities/carrito_entity.dart';

abstract class CarritoRepository {
  Future<CarritoEntity> getCarrito();

  Future<CarritoEntity> agregarProducto({
    required String productoId,
    required int cantidad,
  });

  Future<CarritoEntity> quitarProducto({
    required String productoId,
    required int cantidad,
  });

  Future<CarritoEntity> vaciar();
}
