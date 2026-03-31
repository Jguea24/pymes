import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/carrito_entity.dart';
import '../../domain/usecases/agregar_carrito_usecase.dart';
import '../../domain/usecases/get_carrito_usecase.dart';
import '../../domain/usecases/quitar_carrito_usecase.dart';
import '../../domain/usecases/vaciar_carrito_usecase.dart';
import 'view_state.dart';

class CarritoViewModel extends ChangeNotifier {
  CarritoViewModel({
    required GetCarritoUseCase getCarritoUseCase,
    required AgregarCarritoUseCase agregarCarritoUseCase,
    required QuitarCarritoUseCase quitarCarritoUseCase,
    required VaciarCarritoUseCase vaciarCarritoUseCase,
  })  : _getCarritoUseCase = getCarritoUseCase,
        _agregarCarritoUseCase = agregarCarritoUseCase,
        _quitarCarritoUseCase = quitarCarritoUseCase,
        _vaciarCarritoUseCase = vaciarCarritoUseCase;

  final GetCarritoUseCase _getCarritoUseCase;
  final AgregarCarritoUseCase _agregarCarritoUseCase;
  final QuitarCarritoUseCase _quitarCarritoUseCase;
  final VaciarCarritoUseCase _vaciarCarritoUseCase;

  static const Duration _requestTimeout = Duration(seconds: 20);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  CarritoEntity? _carrito;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  CarritoEntity? get carrito => _carrito;
  int get itemsCount {
    final items = _carrito?.items;
    if (items == null || items.isEmpty) {
      return 0;
    }
    return items.fold<int>(0, (sum, item) => sum + item.cantidad);
  }

  Future<void> loadCarrito() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _getCarritoUseCase().timeout(_requestTimeout);
      _carrito = data;
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al cargar carrito.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<bool> agregar({
    required String productoId,
    int cantidad = 1,
  }) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _agregarCarritoUseCase(
        productoId: productoId,
        cantidad: cantidad,
      ).timeout(_requestTimeout);
      _carrito = data;
      _status = ViewStatus.success;
      notifyListeners();
      await _ensureCarritoLoadedIfEmpty();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al agregar al carrito.';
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

  Future<bool> quitar({
    required String productoId,
    int cantidad = 1,
  }) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _quitarCarritoUseCase(
        productoId: productoId,
        cantidad: cantidad,
      ).timeout(_requestTimeout);
      _carrito = data;
      _status = ViewStatus.success;
      notifyListeners();
      await _ensureCarritoLoadedIfEmpty();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al quitar del carrito.';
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

  Future<bool> vaciar() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _vaciarCarritoUseCase().timeout(_requestTimeout);
      _carrito = data;
      _status = ViewStatus.success;
      notifyListeners();
      await _ensureCarritoLoadedIfEmpty();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al vaciar carrito.';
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
  Future<void> _ensureCarritoLoadedIfEmpty() async {
    if (_carrito != null && _carrito!.items.isNotEmpty) {
      return;
    }
    try {
      final data = await _getCarritoUseCase().timeout(_requestTimeout);
      _carrito = data;
      _status = ViewStatus.success;
      notifyListeners();
    } catch (_) {
      // Silencioso: mantenemos el estado actual si falla el refresh.
    }
  }

}

