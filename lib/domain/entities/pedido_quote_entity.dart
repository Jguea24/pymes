class PedidoQuoteEntity {
  const PedidoQuoteEntity({
    required this.raw,
    this.total,
    this.currency,
    this.distanceKm,
    this.durationMin,
  });

  final Map<String, dynamic> raw;
  final double? total;
  final String? currency;
  final double? distanceKm;
  final double? durationMin;
}
