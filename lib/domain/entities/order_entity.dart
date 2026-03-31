import 'order_item_entity.dart';

class OrderEntity {
  const OrderEntity({
    required this.id,
    required this.items,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final List<OrderItemEntity> items;
  final String status;
  final DateTime createdAt;

  double get total => items.fold(0, (sum, item) => sum + item.subtotal);
}
