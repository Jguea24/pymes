import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/config/env.dart';
import '../../core/errors/api_exception.dart';
import '../../domain/entities/producto_entity.dart';
import '../../domain/entities/producto_input_entity.dart';
import '../../domain/entities/productos_page_entity.dart';
import '../../domain/usecases/create_producto_usecase.dart';
import '../../domain/usecases/list_productos_usecase.dart';
import '../../domain/usecases/update_producto_usecase.dart';
import 'view_state.dart';

class ProductosViewModel extends ChangeNotifier {
  ProductosViewModel({
    required ListProductosUseCase listProductosUseCase,
    required CreateProductoUseCase createProductoUseCase,
    required UpdateProductoUseCase updateProductoUseCase,
  })  : _listProductosUseCase = listProductosUseCase,
        _createProductoUseCase = createProductoUseCase,
        _updateProductoUseCase = updateProductoUseCase;

  final ListProductosUseCase _listProductosUseCase;
  final CreateProductoUseCase _createProductoUseCase;
  final UpdateProductoUseCase _updateProductoUseCase;

  static const Duration _requestTimeout = Duration(seconds: 20);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  final List<ProductoEntity> _productos = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loadingMore = false;
  String _query = '';

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<ProductoEntity> get productos => List.unmodifiable(_productos);
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;
  String get query => _query;

  Future<void> loadProductos({String query = ''}) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    _page = 1;
    _hasMore = true;
    _query = query.trim();
    notifyListeners();

    try {
      final ProductosPageEntity page = await _listProductosUseCase(
        query: _query.isEmpty ? null : _query,
        page: _page,
        pageSize: 20,
      ).timeout(_requestTimeout);

      _productos
        ..clear()
        ..addAll(_filterLocal(page.items));
      _hasMore = page.hasMore;
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al cargar productos. API: . Si usas navegador en otro dispositivo, define API_BASE_URL con la IP de tu PC.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapError(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore) {
      return;
    }

    _loadingMore = true;
    notifyListeners();

    try {
      final nextPage = _page + 1;
      final ProductosPageEntity page = await _listProductosUseCase(
        query: _query.isEmpty ? null : _query,
        page: nextPage,
        pageSize: 20,
      ).timeout(_requestTimeout);

      _page = nextPage;
      _productos.addAll(_filterLocal(page.items));
      _hasMore = page.hasMore;
    } catch (e) {
      _errorMessage = _mapError(e);
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  List<ProductoEntity> _filterLocal(List<ProductoEntity> items) {
    if (_query.isEmpty) {
      return items;
    }
    final lower = _query.toLowerCase();
    return items
        .where((item) => item.nombre.toLowerCase().contains(lower))
        .toList();
  }

  Future<bool> createProducto(ProductoInputEntity input) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _createProductoUseCase(input)
          .timeout(_requestTimeout);
      _productos.insert(0, created);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al crear producto.';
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

  Future<bool> updateProducto({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    if (id.trim().isEmpty) {
      _errorMessage = 'ID de producto invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _updateProductoUseCase(id, data)
          .timeout(_requestTimeout);
      final index = _productos.indexWhere((item) => item.id == id);
      if (index >= 0) {
        _productos[index] = updated;
      }
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage = 'Tiempo agotado al actualizar producto.';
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
}



