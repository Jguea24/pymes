import '../entities/pedido_entity.dart';
import '../entities/pedido_input_entity.dart';
import '../entities/pedido_quote_entity.dart';
import '../entities/pedido_quote_input_entity.dart';

abstract class PedidosRepository {
  Future<List<PedidoEntity>> listPedidos();

  Future<PedidoEntity> createPedido(PedidoInputEntity input);

  Future<PedidoEntity> getPedido(String id);

  Future<PedidoEntity> updatePedido(String id, PedidoInputEntity input);

  Future<void> deletePedido(String id);

  Future<PedidoQuoteEntity> quotePedido(PedidoQuoteInputEntity input);
}
