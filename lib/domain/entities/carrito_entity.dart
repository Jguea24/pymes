import 'carrito_item_entity.dart';

class CarritoEntity {
  const CarritoEntity({
    required this.id,
    required this.items,
    required this.total,
  });

  final String id;
  final List<CarritoItemEntity> items;
  final double total;
}
