import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../../domain/entities/pedido_input_entity.dart';
import '../../domain/entities/pedido_quote_input_entity.dart';
import '../models/pedido_model.dart';
import '../models/pedido_quote_model.dart';

class PedidosRemoteDataSource {
  PedidosRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<PedidoModel>> listPedidos() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.pedidos);
      final list = ApiResponseParser.extractList(
        response.data,
        statusCode: response.statusCode,
      );
      return list
          .whereType<Map<String, dynamic>>()
          .map(PedidoModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PedidoModel> createPedido(PedidoInputEntity input) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.pedidos,
        data: input.toJson(),
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PedidoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PedidoQuoteModel> quotePedido(PedidoQuoteInputEntity input) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.pedidosQuote,
        data: input.toJson(),
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PedidoQuoteModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PedidoModel> getPedido(String id) async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.pedidoById(id));
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PedidoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PedidoModel> updatePedido(String id, PedidoInputEntity input) async {
    try {
      final response = await _dio.patch<dynamic>(
        ApiPaths.pedidoById(id),
        data: input.toJson(),
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return PedidoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deletePedido(String id) async {
    try {
      final response = await _dio.delete<dynamic>(ApiPaths.pedidoById(id));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
