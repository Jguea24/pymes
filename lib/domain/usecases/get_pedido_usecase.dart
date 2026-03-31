import '../entities/pedido_entity.dart';
import '../repositories/pedidos_repository.dart';

class GetPedidoUseCase {
  const GetPedidoUseCase(this._repository);

  final PedidosRepository _repository;

  Future<PedidoEntity> call(String id) {
    return _repository.getPedido(id);
  }
}
