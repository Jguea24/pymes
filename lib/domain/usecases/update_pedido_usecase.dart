import '../entities/pedido_entity.dart';
import '../entities/pedido_input_entity.dart';
import '../repositories/pedidos_repository.dart';

class UpdatePedidoUseCase {
  const UpdatePedidoUseCase(this._repository);

  final PedidosRepository _repository;

  Future<PedidoEntity> call(String id, PedidoInputEntity input) {
    return _repository.updatePedido(id, input);
  }
}
