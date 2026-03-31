import '../entities/producto_entity.dart';
import '../entities/producto_input_entity.dart';
import '../repositories/productos_repository.dart';

class CreateProductoUseCase {
  CreateProductoUseCase(this._repository);

  final ProductosRepository _repository;

  Future<ProductoEntity> call(ProductoInputEntity input) {
    return _repository.createProducto(input);
  }
}
