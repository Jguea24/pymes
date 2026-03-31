import '../../core/utils/json_reader.dart';
import 'producto_model.dart';

class CarritoItemModel {
  const CarritoItemModel({
    required this.id,
    required this.producto,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  final String id;
  final ProductoModel producto;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  factory CarritoItemModel.fromJson(Map<String, dynamic> json) {
    return CarritoItemModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      producto: ProductoModel.fromJson(
        (json['producto'] as Map<String, dynamic>? ?? const {}),
      ),
      cantidad: JsonReader.asInt(json, const ['cantidad', 'quantity', 'qty']),
      precioUnitario: JsonReader.asDouble(
        json,
        const ['precio_unitario', 'unit_price', 'precio'],
      ),
      subtotal: JsonReader.asDouble(json, const ['subtotal', 'total']),
    );
  }
}

class CarritoModel {
  const CarritoModel({
    required this.id,
    required this.items,
    required this.total,
  });

  final String id;
  final List<CarritoItemModel> items;
  final double total;

  factory CarritoModel.fromJson(Map<String, dynamic> json) {
    final itemsRaw = (json['items'] as List?) ?? const [];
    return CarritoModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      items: itemsRaw
          .whereType<Map<String, dynamic>>()
          .map(CarritoItemModel.fromJson)
          .toList(),
      total: JsonReader.asDouble(json, const ['total', 'monto_total']),
    );
  }
}
