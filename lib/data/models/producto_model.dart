import '../../core/utils/json_reader.dart';

class ProductoModel {
  const ProductoModel({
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

  factory ProductoModel.fromJson(Map<String, dynamic> json) {
    return ProductoModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      nombre: JsonReader.asString(
        json,
        const ['nombre', 'name', 'title'],
        fallback: 'Producto',
      ),
      descripcion: JsonReader.asString(
        json,
        const ['descripcion', 'description'],
        fallback: '',
      ),
      precio: JsonReader.asDouble(json, const ['precio', 'price']),
      stock: JsonReader.asInt(json, const ['stock', 'cantidad', 'qty']),
      foto: JsonReader.asString(
        json,
        const ['foto', 'image', 'photo', 'imagen', 'url'],
        fallback: '',
      ),
    );
  }
}
