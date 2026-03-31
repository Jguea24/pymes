import '../entities/pedido_entity.dart';
import '../entities/pedido_input_entity.dart';
import '../repositories/pedidos_repository.dart';

class CreatePedidoUseCase {
  const CreatePedidoUseCase(this._repository);

  final PedidosRepository _repository;

  Future<PedidoEntity> call(PedidoInputEntity input) {
    return _repository.createPedido(input);
  }
}
