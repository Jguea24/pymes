import '../entities/productos_page_entity.dart';
import '../repositories/productos_repository.dart';

class ListProductosUseCase {
  ListProductosUseCase(this._repository);

  final ProductosRepository _repository;

  Future<ProductosPageEntity> call({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) {
    return _repository.listProductos(
      query: query,
      page: page,
      pageSize: pageSize,
    );
  }
}
