import 'package:flutter/foundation.dart';

import '../../domain/entities/carrito_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/order_item_entity.dart';
import '../../domain/entities/pedido_entity.dart';
import '../../domain/entities/pedido_input_entity.dart';
import '../../domain/usecases/create_pedido_usecase.dart';
import '../../domain/usecases/delete_pedido_usecase.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this._createPedidoUseCase, this._deletePedidoUseCase);

  final CreatePedidoUseCase _createPedidoUseCase;
  final DeletePedidoUseCase _deletePedidoUseCase;

  final List<OrderEntity> _orders = [];
  bool _isLoading = false;
  String? _error;

  List<OrderEntity> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get activeCount =>
      _orders.where((order) => order.status != 'completado').length;

  Future<bool> createFromCart(
    CarritoEntity carrito, {
    required PedidoInputEntity pedidoInput,
  }) async {
    if (carrito.items.isEmpty) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1) Crear pedido REAL en backend
      final PedidoEntity pedido = await _createPedidoUseCase(pedidoInput);

      // 2) Usar UUID real del backend
      final items = carrito.items
          .map(
            (item) => OrderItemEntity(
              id: item.id,
              nombre: item.producto.nombre,
              precioUnitario: item.precioUnitario,
              cantidad: item.cantidad,
            ),
          )
          .toList();

      final order = OrderEntity(
        id: pedido.id, // UUID REAL
        items: items,
        status: 'pendiente',
        createdAt: DateTime.now(),
      );

      _orders.insert(0, order);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void markInProgress(String orderId) {
    _updateStatus(orderId, 'en_proceso');
  }

  void markCompleted(String orderId) {
    _updateStatus(orderId, 'completado');
  }

  Future<bool> deleteOrder(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _deletePedidoUseCase(orderId);
      _orders.removeWhere((order) => order.id == orderId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _updateStatus(String orderId, String status) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) return;

    final current = _orders[index];
    _orders[index] = OrderEntity(
      id: current.id,
      items: current.items,
      status: status,
      createdAt: current.createdAt,
    );
    notifyListeners();
  }
}







