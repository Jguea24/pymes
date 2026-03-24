import '../../core/utils/json_reader.dart';

class DeliveryPointModel {
  const DeliveryPointModel({
    required this.id,
    required this.routeId,
    required this.customerName,
    required this.address,
    required this.status,
  });

  final int id;
  final int routeId;
  final String customerName;
  final String address;
  final String status;

  factory DeliveryPointModel.fromJson(Map<String, dynamic> json) {
    final customerValue = json['customer'];
    final customer = customerValue is Map<String, dynamic>
        ? customerValue
        : const <String, dynamic>{};

    final customerName = JsonReader.asString(
      json,
      const ['customer_name'],
      fallback: JsonReader.asString(
        customer,
        const ['name', 'full_name', 'business_name'],
        fallback: 'Cliente sin nombre',
      ),
    );

    final address = JsonReader.asString(
      json,
      const ['address', 'full_address', 'delivery_address'],
      fallback: JsonReader.asString(
        customer,
        const ['address', 'full_address'],
        fallback: '-',
      ),
    );

    return DeliveryPointModel(
      id: JsonReader.asInt(json, const ['id', 'pk']),
      routeId: JsonReader.asNestedId(
        json,
        const ['route', 'route_id'],
      ),
      customerName: customerName,
      address: address,
      status: JsonReader.asString(
        json,
        const ['status', 'state'],
        fallback: 'pending',
      ),
    );
  }
}
