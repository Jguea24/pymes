import '../entities/producto_entity.dart';
import '../entities/productos_page_entity.dart';
import '../entities/producto_input_entity.dart';

abstract class ProductosRepository {
  Future<ProductosPageEntity> listProductos({String? query, int page = 1, int pageSize = 20});

  Future<ProductoEntity> createProducto(ProductoInputEntity input);

  Future<ProductoEntity> updateProducto(
    String id,
    Map<String, dynamic> data,
  );
}
