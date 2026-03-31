class PedidoQuoteInputEntity {
  const PedidoQuoteInputEntity({
    required this.origenLatitud,
    required this.origenLongitud,
    required this.destinoLatitud,
    required this.destinoLongitud,
  });

  final double origenLatitud;
  final double origenLongitud;
  final double destinoLatitud;
  final double destinoLongitud;

  Map<String, dynamic> toJson() {
    return {
      'origen_latitud': origenLatitud,
      'origen_longitud': origenLongitud,
      'destino_latitud': destinoLatitud,
      'destino_longitud': destinoLongitud,
    };
  }
}
