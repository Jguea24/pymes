import '../../core/utils/json_reader.dart';

class DeliveryPointModel {
  const DeliveryPointModel({
    required this.id,
    required this.routeId,
    required this.customerName,
    required this.address,
    required this.status,
  });

  final String id;
  final String routeId;
  final String customerName;
  final String address;
  final String status;

  factory DeliveryPointModel.fromJson(Map<String, dynamic> json) {
    final customerValue = json['customer'] ?? json['cliente'];
    final customer = customerValue is Map<String, dynamic>
        ? customerValue
        : const <String, dynamic>{};

    final customerName = JsonReader.asString(
      json,
      const ['customer_name', 'cliente_nombre', 'customer', 'cliente'],
      fallback: JsonReader.asString(
        customer,
        const ['name', 'full_name', 'business_name', 'nombre'],
        fallback: 'Cliente sin nombre',
      ),
    );

    final address = JsonReader.asString(
      json,
      const ['address', 'direccion', 'full_address', 'delivery_address'],
      fallback: JsonReader.asString(
        customer,
        const ['address', 'direccion', 'full_address'],
        fallback: '-',
      ),
    );

    return DeliveryPointModel(
      id: JsonReader.asStringId(json, const ['uuid', 'id', 'pk']),
      routeId: JsonReader.asStringId(
        json,
        const ['ruta', 'route', 'route_id', 'ruta_id'],
      ),
      customerName: customerName,
      address: address,
      status: JsonReader.asString(
        json,
        const ['status', 'estado', 'state'],
        fallback: 'PENDIENTE',
      ),
    );
  }
}
