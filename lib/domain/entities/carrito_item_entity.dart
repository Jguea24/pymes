import 'producto_entity.dart';

class CarritoItemEntity {
  const CarritoItemEntity({
    required this.id,
    required this.producto,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  final String id;
  final ProductoEntity producto;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
}
