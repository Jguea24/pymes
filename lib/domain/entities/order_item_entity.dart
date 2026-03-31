class OrderItemEntity {
  const OrderItemEntity({
    required this.id,
    required this.nombre,
    required this.precioUnitario,
    required this.cantidad,
  });

  final String id;
  final String nombre;
  final double precioUnitario;
  final int cantidad;

  double get subtotal => precioUnitario * cantidad;
}
