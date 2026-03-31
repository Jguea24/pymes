import '../../domain/entities/carrito_entity.dart';
import '../../domain/repositories/carrito_repository.dart';
import '../datasources/carrito_remote_ds.dart';
import '../mappers/carrito_mapper.dart';

class CarritoRepositoryImpl implements CarritoRepository {
  CarritoRepositoryImpl(this._remoteDataSource);

  final CarritoRemoteDataSource _remoteDataSource;

  @override
  Future<CarritoEntity> getCarrito() async {
    final cart = await _remoteDataSource.getCarrito();
    return carritoToEntity(cart);
  }

  @override
  Future<CarritoEntity> agregarProducto({
    required String productoId,
    required int cantidad,
  }) async {
    final cart = await _remoteDataSource.agregarProducto(
      productoId: productoId,
      cantidad: cantidad,
    );
    return carritoToEntity(cart);
  }

  @override
  Future<CarritoEntity> quitarProducto({
    required String productoId,
    required int cantidad,
  }) async {
    final cart = await _remoteDataSource.quitarProducto(
      productoId: productoId,
      cantidad: cantidad,
    );
    return carritoToEntity(cart);
  }

  @override
  Future<CarritoEntity> vaciar() async {
    final cart = await _remoteDataSource.vaciar();
    return carritoToEntity(cart);
  }
}
