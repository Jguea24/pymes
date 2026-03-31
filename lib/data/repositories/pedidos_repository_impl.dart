import '../../domain/entities/pedido_entity.dart';
import '../../domain/entities/pedido_input_entity.dart';
import '../../domain/entities/pedido_quote_entity.dart';
import '../../domain/entities/pedido_quote_input_entity.dart';
import '../../domain/repositories/pedidos_repository.dart';
import '../datasources/pedidos_remote_ds.dart';
import '../mappers/pedido_mapper.dart';
import '../mappers/pedido_quote_mapper.dart';

class PedidosRepositoryImpl implements PedidosRepository {
  PedidosRepositoryImpl(this._remoteDataSource);

  final PedidosRemoteDataSource _remoteDataSource;

  @override
  Future<List<PedidoEntity>> listPedidos() async {
    final items = await _remoteDataSource.listPedidos();
    return items.map(pedidoToEntity).toList();
  }

  @override
  Future<PedidoEntity> createPedido(PedidoInputEntity input) async {
    final item = await _remoteDataSource.createPedido(input);
    return pedidoToEntity(item);
  }

  @override
  Future<PedidoEntity> getPedido(String id) async {
    final item = await _remoteDataSource.getPedido(id);
    return pedidoToEntity(item);
  }

  @override
  Future<PedidoEntity> updatePedido(String id, PedidoInputEntity input) async {
    final item = await _remoteDataSource.updatePedido(id, input);
    return pedidoToEntity(item);
  }

  @override
  Future<void> deletePedido(String id) {
    return _remoteDataSource.deletePedido(id);
  }

  @override
  Future<PedidoQuoteEntity> quotePedido(PedidoQuoteInputEntity input) async {
    final quote = await _remoteDataSource.quotePedido(input);
    return pedidoQuoteToEntity(quote);
  }
}
