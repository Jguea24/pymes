import '../../core/utils/json_reader.dart';

class RouteModel {
  const RouteModel({
    required this.id,
    required this.status,
    this.code,
    this.name,
    this.date,
    this.driverId,
  });

  final String id;
  final String status;
  final String? code;
  final String? name;
  final String? date;
  final String? driverId;

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    var id = JsonReader.asStringId(
      json,
      const [
        'uuid',
        'id',
        'pk',
        'route_id',
        'routeId',
        'ruta_id',
      ],
      fallback: '',
    );

    if (id.isEmpty && json['route'] is Map<String, dynamic>) {
      id = JsonReader.asStringId(
        json['route'] as Map<String, dynamic>,
        const [
          'uuid',
          'id',
          'pk',
          'route_id',
          'routeId',
          'ruta_id',
        ],
        fallback: '',
      );
    }

    final name = JsonReader.asString(
      json,
      const ['name', 'nombre', 'title', 'description'],
      fallback: id.isNotEmpty ? 'Ruta $id' : 'Ruta',
    );

    final code = JsonReader.asString(
      json,
      const [
        'display_code',
        'displayCode',
        'code',
        'codigo',
        'route_code',
        'reference',
        'slug',
      ],
      fallback: '',
    );

    final driverId = JsonReader.asStringId(
      json,
      const ['repartidor', 'driver', 'driver_id', 'driverId', 'repartidor_id'],
      fallback: '',
    );

    return RouteModel(
      id: id,
      code: code.isNotEmpty ? code : null,
      name: name,
      status: JsonReader.asString(
        json,
        const ['status', 'estado', 'state'],
        fallback: 'PENDIENTE',
      ),
      date: JsonReader.asString(
        json,
        const ['date', 'fecha', 'route_date', 'scheduled_date'],
        fallback: '',
      ),
      driverId: driverId.isNotEmpty ? driverId : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': id,
      'display_code': code,
      'code': code,
      'name': name,
      'status': status,
      'date': date,
      'repartidor': driverId,
    };
  }
}
