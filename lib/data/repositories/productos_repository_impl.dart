import '../../domain/entities/producto_entity.dart';
import '../../domain/entities/producto_input_entity.dart';
import '../../domain/entities/productos_page_entity.dart';
import '../../domain/repositories/productos_repository.dart';
import '../datasources/productos_remote_ds.dart';
import '../mappers/producto_mapper.dart';

class ProductosRepositoryImpl implements ProductosRepository {
  ProductosRepositoryImpl(this._remoteDataSource);

  final ProductosRemoteDataSource _remoteDataSource;

  @override
  Future<ProductosPageEntity> listProductos({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _remoteDataSource.listProductos(
      query: query,
      page: page,
      pageSize: pageSize,
    );
    return ProductosPageEntity(
      items: response.items.map(productoToEntity).toList(),
      hasMore: response.hasMore,
    );
  }

  @override
  Future<ProductoEntity> createProducto(ProductoInputEntity input) async {
    final item = await _remoteDataSource.createProducto(input);
    return productoToEntity(item);
  }

  @override
  Future<ProductoEntity> updateProducto(
    String id,
    Map<String, dynamic> data,
  ) async {
    final item = await _remoteDataSource.updateProducto(id, data);
    return productoToEntity(item);
  }
}
