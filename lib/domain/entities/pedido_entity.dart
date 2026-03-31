class PedidoEntity {
  const PedidoEntity({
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
}
