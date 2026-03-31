import '../repositories/pedidos_repository.dart';

class DeletePedidoUseCase {
  const DeletePedidoUseCase(this._repository);

  final PedidosRepository _repository;

  Future<void> call(String id) {
    return _repository.deletePedido(id);
  }
}
