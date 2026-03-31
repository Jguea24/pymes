import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../models/route_model.dart';

class RoutesRemoteDataSource {
  RoutesRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<RouteModel>> getRoutes() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.rutas);
      final list = ApiResponseParser.extractList(
        response.data,
        statusCode: response.statusCode,
      );
      return list
          .whereType<Map<String, dynamic>>()
          .map(RouteModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<RouteModel> createRoute({
    required String driverId,
    required String date,
    required String status,
    required List<String> pedidoIds,
  }) async {
    if (pedidoIds.length < 1) {
      throw ApiException(
        message: 'Debes enviar al menos 1 pedido para crear la ruta.',
      );
    }

    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.rutas,
        data: {
          'repartidor': driverId,
          'fecha': date,
          'estado': status,
          'pedido_ids': pedidoIds,
        },
      );

      final route = _extractRouteFromResponse(
        response.data,
        statusCode: response.statusCode,
      );

      if (route != null) {
        return route;
      }

      throw ApiException(
        message:
            'Ruta creada, pero la API no devolvio datos. Recarga la lista de rutas.',
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<RouteModel> updateRoute({
    required String id,
    required String status,
    required String date,
  }) async {
    if (id.trim().isEmpty) {
      throw ApiException(
        message: 'No se puede actualizar la ruta porque no tiene ID valido.',
      );
    }

    try {
      final response = await _dio.patch<dynamic>(
        ApiPaths.rutaById(id),
        data: {
          'estado': status,
          'fecha': date,
        },
      );

      final route = _extractRouteFromResponse(
        response.data,
        statusCode: response.statusCode,
      );
      if (route != null) {
        return route;
      }

      return RouteModel(
        id: id,
        status: status,
        date: date,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteRoute(String id) async {
    if (id.trim().isEmpty) {
      throw ApiException(
        message: 'No se puede eliminar la ruta porque no tiene ID valido.',
      );
    }

    try {
      final response = await _dio.delete<dynamic>(ApiPaths.rutaById(id));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> assignDriver({
    required String routeId,
    required String driverId,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.rutaAsignarRepartidor(routeId),
        data: {'repartidor_id': driverId},
      );
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> startRoute(String routeId) async {
    try {
      final response = await _dio.post<dynamic>(ApiPaths.rutaIniciar(routeId));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> completeRoute(String routeId) async {
    try {
      final response = await _dio.post<dynamic>(ApiPaths.rutaCompletar(routeId));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> optimizeRoute(String routeId) async {
    try {
      final response = await _dio.post<dynamic>(ApiPaths.rutaOptimizar(routeId));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  RouteModel? _extractRouteFromResponse(dynamic raw, {int? statusCode}) {
    try {
      final map = ApiResponseParser.extractMap(raw, statusCode: statusCode);
      return RouteModel.fromJson(map);
    } catch (_) {
      if (raw is Map<String, dynamic>) {
        if (raw['data'] is Map<String, dynamic>) {
          return RouteModel.fromJson(raw['data'] as Map<String, dynamic>);
        }
        if (raw['route'] is Map<String, dynamic>) {
          return RouteModel.fromJson(raw['route'] as Map<String, dynamic>);
        }
      }
      return null;
    }
  }
}
