import '../entities/pedido_entity.dart';
import '../repositories/pedidos_repository.dart';

class ListPedidosUseCase {
  const ListPedidosUseCase(this._repository);

  final PedidosRepository _repository;

  Future<List<PedidoEntity>> call() {
    return _repository.listPedidos();
  }
}
