class ProductoEntity {
  const ProductoEntity({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    this.descripcion,
    this.foto,
  });

  final String id;
  final String nombre;
  final double precio;
  final int stock;
  final String? descripcion;
  final String? foto;
}
