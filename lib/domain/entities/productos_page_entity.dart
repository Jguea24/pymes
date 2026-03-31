import 'producto_entity.dart';

class ProductosPageEntity {
  const ProductosPageEntity({
    required this.items,
    required this.hasMore,
  });

  final List<ProductoEntity> items;
  final bool hasMore;
}
