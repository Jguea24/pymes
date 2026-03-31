import '../entities/producto_entity.dart';
import '../repositories/productos_repository.dart';

class UpdateProductoUseCase {
  UpdateProductoUseCase(this._repository);

  final ProductosRepository _repository;

  Future<ProductoEntity> call(String id, Map<String, dynamic> data) {
    return _repository.updateProducto(id, data);
  }
}
