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
      final response = await _dio.get<dynamic>(ApiPaths.routes);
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
    required String code,
    required String name,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.routes,
        data: {
          'code': code,
          'name': name,
        },
      );
      return RouteModel.fromJson(
        ApiResponseParser.extractMap(
          response.data,
          statusCode: response.statusCode,
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<RouteModel> updateRoute({
    required int id,
    required String code,
    required String name,
    required String status,
  }) async {
    try {
      final response = await _dio.put<dynamic>(
        ApiPaths.routeById(id),
        data: {
          'code': code,
          'name': name,
          'status': status,
        },
      );
      return RouteModel.fromJson(
        ApiResponseParser.extractMap(
          response.data,
          statusCode: response.statusCode,
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteRoute(int id) async {
    try {
      final response = await _dio.delete<dynamic>(ApiPaths.routeById(id));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
