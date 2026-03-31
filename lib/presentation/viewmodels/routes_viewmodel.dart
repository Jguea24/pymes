import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/config/env.dart';
import '../../core/errors/api_exception.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/routes_repository.dart';
import '../../domain/usecases/get_routes_usecase.dart';
import 'view_state.dart';

class RoutesViewModel extends ChangeNotifier {
  RoutesViewModel({
    required GetRoutesUseCase getRoutesUseCase,
    required RoutesRepository routesRepository,
  })  : _getRoutesUseCase = getRoutesUseCase,
        _routesRepository = routesRepository;

  final GetRoutesUseCase _getRoutesUseCase;
  final RoutesRepository _routesRepository;

  static const Duration _routesTimeout = Duration(seconds: 26);
  static const Duration _mutationTimeout = Duration(seconds: 25);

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
          'No se pudo cargar rutas a tiempo. API: ${Env.baseUrl}. Si usas navegador en otro dispositivo, define API_BASE_URL con la IP de tu PC.';
      _status = ViewStatus.error;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
    }

    notifyListeners();
  }

  Future<bool> createRoute({
    required String driverId,
    required String date,
    required String status,
    required List<String> pedidoIds,
  }) async {
    final localValidationError = _validateCreateInput(
      driverId: driverId,
      date: date,
      pedidoIds: pedidoIds,
    );

    if (localValidationError != null) {
      _errorMessage = localValidationError;
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final route = await _routesRepository
          .createRoute(
            driverId: driverId,
            date: date,
            status: status,
            pedidoIds: pedidoIds,
          )
          .timeout(_mutationTimeout);
      _routes.insert(0, route);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al crear la ruta. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRoute({
    required String id,
    required String status,
    required String date,
  }) async {
    if (id.trim().isEmpty) {
      _errorMessage =
          'Esta ruta no tiene ID valido de API. Recarga la lista antes de editar.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _routesRepository
          .updateRoute(
            id: id,
            status: status,
            date: date,
          )
          .timeout(_mutationTimeout);

      final index = _routes.indexWhere((route) => route.id == id);
      if (index >= 0) {
        _routes[index] = updated;
      }

      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al actualizar la ruta. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRoute(String id) async {
    if (id.trim().isEmpty) {
      _errorMessage =
          'Esta ruta no tiene ID valido de API. Recarga la lista antes de eliminar.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _routesRepository.deleteRoute(id).timeout(_mutationTimeout);
      _routes.removeWhere((route) => route.id == id);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al eliminar la ruta. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> assignDriver({
    required String routeId,
    required String driverId,
  }) async {
    if (routeId.trim().isEmpty || driverId.trim().isEmpty) {
      _errorMessage = 'ID de ruta o repartidor invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _routesRepository
          .assignDriver(routeId: routeId, driverId: driverId)
          .timeout(_mutationTimeout);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al asignar repartidor. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> startRoute(String routeId) async {
    if (routeId.trim().isEmpty) {
      _errorMessage = 'ID de ruta invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _routesRepository.startRoute(routeId).timeout(_mutationTimeout);
      _replaceRouteStatus(routeId, 'EN_PROGRESO');
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al iniciar la ruta. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeRoute(String routeId) async {
    if (routeId.trim().isEmpty) {
      _errorMessage = 'ID de ruta invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _routesRepository.completeRoute(routeId).timeout(_mutationTimeout);
      _replaceRouteStatus(routeId, 'COMPLETADA');
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al completar la ruta. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> optimizeRoute(String routeId) async {
    if (routeId.trim().isEmpty) {
      _errorMessage = 'ID de ruta invalido.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }

    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _routesRepository.optimizeRoute(routeId).timeout(_mutationTimeout);
      _status = ViewStatus.success;
      notifyListeners();
      return true;
    } on TimeoutException {
      _errorMessage =
          'Tiempo agotado al optimizar la ruta. Verifica tu conexion y reintenta.';
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = _mapErrorMessage(e);
      _status = ViewStatus.error;
      notifyListeners();
      return false;
    }
  }

  void _replaceRouteStatus(String routeId, String nextStatus) {
    final index = _routes.indexWhere((route) => route.id == routeId);
    if (index < 0) {
      return;
    }

    final current = _routes[index];
    _routes[index] = RouteEntity(
      id: current.id,
      code: current.code,
      name: current.name,
      status: nextStatus,
      date: current.date,
      driverId: current.driverId,
    );
  }

  String _mapErrorMessage(Object error) {
    if (error is ApiException) {
      final detailsText = _formatDetails(error.details);
      if (detailsText.isNotEmpty) {
        return '${error.message} $detailsText';
      }
      return error.message;
    }
    return error.toString();
  }

  String? _validateCreateInput({
    required String driverId,
    required String date,
    required List<String> pedidoIds,
  }) {
    if (driverId.trim().isEmpty) {
      return 'Ingresa el UUID del repartidor.';
    }

    if (date.trim().isEmpty) {
      return 'Ingresa la fecha de la ruta (yyyy-MM-dd).';
    }

    final parsedDate = DateTime.tryParse(date);
    if (parsedDate == null) {
      return 'Fecha invalida. Usa formato yyyy-MM-dd.';
    }

    if (pedidoIds.isEmpty) {
      return 'Debes agregar al menos 1 pedido.';
    }

    return null;
  }

  String _formatDetails(dynamic details) {
    if (details == null) {
      return '';
    }

    if (details is String) {
      final value = details.trim();
      return value.isEmpty ? '' : value;
    }

    if (details is List) {
      final items = details
          .map((item) => _formatDetails(item))
          .where((item) => item.isNotEmpty)
          .toList();
      return items.join(' | ');
    }

    if (details is Map) {
      final items = <String>[];
      for (final entry in details.entries) {
        final valueText = _formatDetails(entry.value);
        if (valueText.isNotEmpty) {
          items.add('${entry.key}: $valueText');
        }
      }
      return items.join(' | ');
    }

    return details.toString();
  }
}
