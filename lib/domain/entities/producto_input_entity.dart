class ProductoInputEntity {
  const ProductoInputEntity({
    required this.nombre,
    required this.precio,
    required this.stock,
    this.descripcion,
    this.fotoPath,
  });

  final String nombre;
  final double precio;
  final int stock;
  final String? descripcion;
  final String? fotoPath;

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      if (descripcion != null) 'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
    };
  }
}
