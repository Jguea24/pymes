import '../../core/utils/json_reader.dart';

class RouteModel {
  const RouteModel({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
  });

  final int id;
  final String code;
  final String name;
  final String status;

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    final id = JsonReader.asInt(json, const ['id', 'pk']);
    return RouteModel(
      id: id,
      code: JsonReader.asString(
        json,
        const ['code', 'route_code', 'reference', 'slug'],
        fallback: 'ROUTE-$id',
      ),
      name: JsonReader.asString(
        json,
        const ['name', 'title', 'description'],
        fallback: 'Ruta $id',
      ),
      status: JsonReader.asString(
        json,
        const ['status', 'state'],
        fallback: 'pending',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'status': status,
    };
  }
}
