class PedidoInputEntity {
  const PedidoInputEntity({
    required this.clienteNombre,
    required this.clienteTelefono,
    required this.direccion,
    required this.latitud,
    required this.longitud,
    required this.estado,
    this.origenDireccion,
    this.origenLatitud,
    this.origenLongitud,
    this.destinoLatitud,
    this.destinoLongitud,
    this.ventanaInicio,
    this.ventanaFin,
    this.notas,
  });

  final String clienteNombre;
  final String clienteTelefono;
  final String direccion;
  final double latitud;
  final double longitud;
  final String estado;
  final String? origenDireccion;
  final double? origenLatitud;
  final double? origenLongitud;
  final double? destinoLatitud;
  final double? destinoLongitud;
  final String? ventanaInicio;
  final String? ventanaFin;
  final String? notas;

  Map<String, dynamic> toJson() {
    final destinoLat = destinoLatitud ?? latitud;
    final destinoLng = destinoLongitud ?? longitud;

    return {
      'cliente_nombre': clienteNombre,
      'cliente_telefono': clienteTelefono,
      'origen_direccion': origenDireccion,
      'origen_latitud': origenLatitud,
      'origen_longitud': origenLongitud,
      'direccion': direccion,
      'latitud': destinoLat,
      'longitud': destinoLng,
      'destino_latitud': destinoLat,
      'destino_longitud': destinoLng,
      'estado': estado,
      'ventana_inicio': ventanaInicio,
      'ventana_fin': ventanaFin,
      'notas': notas,
    };
  }
}
