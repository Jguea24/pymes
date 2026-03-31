import '../entities/pedido_quote_entity.dart';
import '../entities/pedido_quote_input_entity.dart';
import '../repositories/pedidos_repository.dart';

class QuotePedidoUseCase {
  const QuotePedidoUseCase(this._repository);

  final PedidosRepository _repository;

  Future<PedidoQuoteEntity> call(PedidoQuoteInputEntity input) {
    return _repository.quotePedido(input);
  }
}
