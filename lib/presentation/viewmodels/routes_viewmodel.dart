import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/routes_repository.dart';
import '../../domain/usecases/get_routes_usecase.dart';
import 'view_state.dart';

class RoutesViewModel extends ChangeNotifier {
  RoutesViewModel({
    required GetRoutesUseCase getRoutesUseCase,
    required RoutesRepository routesRepository,
  }) : _getRoutesUseCase = getRoutesUseCase,
       _routesRepository = routesRepository;

  final GetRoutesUseCase _getRoutesUseCase;
  final RoutesRepository _routesRepository;

  static const Duration _routesTimeout = Duration(seconds: 20);

  ViewStatus _status = ViewStatus.idle;
  String? _errorMessage;
  final List<RouteEntity> _routes = [];

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<RouteEntity> get routes => List.unmodifiable(_routes);

  Future<void> loadRoutes() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _getRoutesUseCase().timeout(_routesTimeout);
      _routes
        ..clear()
        ..addAll(data);
      _status = ViewStatus.success;
    } on TimeoutException {
      _errorMessage =
          'No se pudo cargar rutas a tiempo. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<bool> createRoute({
    required String code,
    required String name,
  }) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final route = await _routesRepository.createRoute(code: code, name: name);
      _routes.insert(0, route);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRoute({
    required int id,
    required String code,
    required String name,
    required String status,
  }) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _routesRepository.updateRoute(
        id: id,
        code: code,
        name: name,
        status: status,
      );

      final index = _routes.indexWhere((route) => route.id == id);
      if (index >= 0) {
        _routes[index] = updated;
      }

      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRoute(int id) async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _routesRepository.deleteRoute(id);
      _routes.removeWhere((route) => route.id == id);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  String _mapErrorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return error.toString();
  }
}
