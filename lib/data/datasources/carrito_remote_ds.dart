import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../models/carrito_model.dart';

class CarritoRemoteDataSource {
  CarritoRemoteDataSource(this._dio);

  final Dio _dio;

  Future<CarritoModel> getCarrito() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.carrito);
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return CarritoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<CarritoModel> agregarProducto({
    required String productoId,
    required int cantidad,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.carritoAgregar,
        data: {
          'producto_id': productoId,
          'cantidad': cantidad,
        },
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return CarritoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<CarritoModel> quitarProducto({
    required String productoId,
    required int cantidad,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.carritoQuitar,
        data: {
          'producto_id': productoId,
          'cantidad': cantidad,
        },
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return CarritoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<CarritoModel> vaciar() async {
    try {
      final response = await _dio.post<dynamic>(ApiPaths.carritoVaciar);
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return CarritoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
