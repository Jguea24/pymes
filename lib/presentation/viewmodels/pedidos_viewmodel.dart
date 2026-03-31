import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/pedido_entity.dart';
import '../../domain/entities/pedido_input_entity.dart';
import '../../domain/entities/pedido_quote_entity.dart';
import '../../domain/entities/pedido_quote_input_entity.dart';
import '../../domain/usecases/create_pedido_usecase.dart';
import '../../domain/usecases/delete_pedido_usecase.dart';
import '../../domain/usecases/list_pedidos_usecase.dart';
import '../../domain/usecases/quote_pedido_usecase.dart';
import '../../domain/usecases/update_pedido_usecase.dart';
import 'view_state.dart';

class PedidosViewModel extends ChangeNotifier {
  PedidosViewModel({
    required ListPedidosUseCase listPedidosUseCase,
    required CreatePedidoUseCase createPedidoUseCase,
    required UpdatePedidoUseCase updatePedidoUseCase,
    required DeletePedidoUseCase deletePedidoUseCase,
    required QuotePedidoUseCase quotePedidoUseCase,
  })  : _listPedidosUseCase = listPedidosUseCase,
        _createPedidoUseCase = createPedidoUseCase,
        _updatePedidoUseCase = updatePedidoUseCase,
        _deletePedidoUseCase = deletePedidoUseCase,
        _quotePedidoUseCase = quotePedidoUseCase;

  final ListPedidosUseCase _listPedidosUseCase;
  final CreatePedidoUseCase _createPedidoUseCase;
  final UpdatePedidoUseCase _updatePedidoUseCase;
  final DeletePedidoUseCase _deletePedidoUseCase;
  final QuotePedidoUseCase _quotePedidoUseCase;

  static const Duration _requestTimeout = Duration(seconds: 20);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  final List<PedidoEntity> _pedidos = [];

  ViewStatus _quoteStatus = ViewStatus.idle;
  String? _quoteErrorMessage;
  PedidoQuoteEntity? _quote;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<PedidoEntity> get pedidos => List.unmodifiable(_pedidos);

  ViewStatus get quoteStatus => _quoteStatus;
  String? get quoteErrorMessage => _quoteErrorMessage;
  PedidoQuoteEntity? get quote => _quote;

  Future<void> loadPedidos() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _listPedidosUseCase().timeout(_requestTimeout);
      _pedidos
        ..clear()
        ..addAll(data);
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al cargar pedidos.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<bool> quotePedido(PedidoQuoteInputEntity input) async {
    _quoteStatus = ViewStatus.loading;
    _quoteErrorMessage = null;
    notifyListeners();

    try {
      _quote = await _quotePedidoUseCase(input).timeout(_requestTimeout);
      _quoteStatus = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _quoteErrorMessage = 'Tiempo agotado al cotizar envio.';
      _quoteStatus = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _quoteErrorMessage = _mapError(e);
      _quoteStatus = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> createPedido(PedidoInputEntity input) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _createPedidoUseCase(input).timeout(_requestTimeout);
      _pedidos.insert(0, created);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al crear pedido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePedido({
    required String id,
    required PedidoInputEntity input,
  }) async {
    if (id.trim().isEmpty) {
      _errorMessage = 'ID de pedido invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _updatePedidoUseCase(id, input)
          .timeout(_requestTimeout);
      final index = _pedidos.indexWhere((pedido) => pedido.id == id);
      if (index >= 0) {
        _pedidos[index] = updated;
      }
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al actualizar pedido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePedido(String id) async {
    if (id.trim().isEmpty) {
      _errorMessage = 'ID de pedido invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _deletePedidoUseCase(id).timeout(_requestTimeout);
      _pedidos.removeWhere((pedido) => pedido.id == id);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al eliminar pedido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  void clearStatus() {
    _status = ViewStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void clearQuote() {
    _quoteStatus = ViewStatus.idle;
    _quoteErrorMessage = null;
    _quote = null;
    notifyListeners();
  }

  String _mapError(Object error) {
    if (error is ApiException) {
      final details = _formatDetails(error.details);
      return details.isNotEmpty ? '${error.message} $details' : error.message;
    }
    return error.toString();
  }

  String _formatDetails(dynamic details) {
    if (details == null) {
      return '';
    }
    if (details is String) {
      return details.trim();
    }
    if (details is List) {
      return details
          .map((item) => _formatDetails(item))
          .where((item) => item.isNotEmpty)
          .join(' | ');
    }
    if (details is Map) {
      final values = <String>[];
      for (final entry in details.entries) {
        final text = _formatDetails(entry.value);
        if (text.isNotEmpty) {
          values.add('${entry.key}: $text');
        }
      }
      return values.join(' | ');
    }
    return details.toString();
  }
}
