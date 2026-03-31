import '../../core/utils/json_reader.dart';

class PedidoQuoteModel {
  const PedidoQuoteModel({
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

  factory PedidoQuoteModel.fromJson(Map<String, dynamic> json) {
    final total = JsonReader.asDouble(
      json,
      const ['total', 'precio', 'monto', 'amount', 'cost'],
      fallback: 0,
    );
    final currency = JsonReader.asString(
      json,
      const ['currency', 'moneda', 'divisa'],
      fallback: '',
    );
    final distance = JsonReader.asDouble(
      json,
      const ['distance_km', 'distancia_km', 'distance', 'km'],
      fallback: 0,
    );
    final duration = JsonReader.asDouble(
      json,
      const ['duration_min', 'duration', 'minutes', 'minutos'],
      fallback: 0,
    );

    return PedidoQuoteModel(
      raw: json,
      total: total == 0 ? null : total,
      currency: currency.isEmpty ? null : currency,
      distanceKm: distance == 0 ? null : distance,
      durationMin: duration == 0 ? null : duration,
    );
  }
}
