import '../../domain/entities/pedido_quote_entity.dart';
import '../models/pedido_quote_model.dart';

PedidoQuoteEntity pedidoQuoteToEntity(PedidoQuoteModel model) {
  return PedidoQuoteEntity(
    raw: model.raw,
    total: model.total,
    currency: model.currency,
    distanceKm: model.distanceKm,
    durationMin: model.durationMin,
  );
}
