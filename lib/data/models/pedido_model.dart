import '../../core/utils/json_reader.dart';

class PedidoModel {
  const PedidoModel({
    required this.id,
    required this.clienteNombre,
    required this.clienteTelefono,
    required this.direccion,
    required this.latitud,
    required this.longitud,
    required this.estado,
    this.ventanaInicio,
    this.ventanaFin,
    this.notas,
  });

  final String id;
  final String clienteNombre;
  final String clienteTelefono;
  final String direccion;
  final double latitud;
  final double longitud;
  final String estado;
  final String? ventanaInicio;
  final String? ventanaFin;
  final String? notas;

  factory PedidoModel.fromJson(Map<String, dynamic> json) {
    return PedidoModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      clienteNombre: JsonReader.asString(
        json,
        const ['cliente_nombre', 'customer_name', 'customer'],
        fallback: 'Cliente',
      ),
      clienteTelefono: JsonReader.asString(
        json,
        const ['cliente_telefono', 'customer_phone', 'phone'],
        fallback: '',
      ),
      direccion: JsonReader.asString(
        json,
        const ['direccion', 'address', 'delivery_address'],
        fallback: '-',
      ),
      latitud: JsonReader.asDouble(json, const ['latitud', 'latitude', 'lat']),
      longitud: JsonReader.asDouble(
        json,
        const ['longitud', 'longitude', 'lng', 'lon'],
      ),
      estado: JsonReader.asString(
        json,
        const ['estado', 'status', 'state'],
        fallback: 'PENDIENTE',
      ),
      ventanaInicio: JsonReader.asString(
        json,
        const ['ventana_inicio', 'window_start', 'start_window'],
        fallback: '',
      ),
      ventanaFin: JsonReader.asString(
        json,
        const ['ventana_fin', 'window_end', 'end_window'],
        fallback: '',
      ),
      notas: JsonReader.asString(
        json,
        const ['notas', 'notes'],
        fallback: '',
      ),
    );
  }
}
