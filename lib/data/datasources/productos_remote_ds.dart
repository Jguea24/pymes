import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../../domain/entities/producto_input_entity.dart';
import '../models/producto_model.dart';

class ProductosPageResponse {
  const ProductosPageResponse({
    required this.items,
    required this.hasMore,
  });

  final List<ProductoModel> items;
  final bool hasMore;
}

class ProductosRemoteDataSource {
  ProductosRemoteDataSource(this._dio);

  final Dio _dio;

  Future<ProductosPageResponse> listProductos({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'page_size': pageSize,
      };
      if (query != null && query.trim().isNotEmpty) {
        params['search'] = query.trim();
      }

      final response = await _dio.get<dynamic>(
        ApiPaths.productos,
        queryParameters: params,
      );

      if (kDebugMode) {
        debugPrint('GET  -> ');
        debugPrint('DATA: ');
      }

      final raw = response.data;
      ApiResponseParser.throwIfApiError(raw, statusCode: response.statusCode);

            List<dynamic> list = const [];
      bool hasMore = false;

      List<dynamic> extractList(dynamic source) {
        if (source is List) {
          return source;
        }
        if (source is Map<String, dynamic>) {
          final results = source['results'];
          if (results is List) {
            return results;
          }
          final items = source['items'];
          if (items is List) {
            return items;
          }
          final productos = source['productos'];
          if (productos is List) {
            return productos;
          }
          final data = source['data'];
          if (data is List) {
            return data;
          }
        }
        return const [];
      }

      Map<String, dynamic>? paginationSource;
      dynamic data = raw;

      if (raw is Map<String, dynamic>) {
        final status = raw['status']?.toString().toLowerCase();
        if (status == 'success' && raw.containsKey('data')) {
          data = raw['data'];
        } else if (raw.containsKey('data')) {
          data = raw['data'] ?? raw;
        }
      }

      list = extractList(data);
      if (list.isEmpty) {
        list = extractList(raw);
      }

      if (data is Map<String, dynamic>) {
        paginationSource = data;
      } else if (raw is Map<String, dynamic>) {
        paginationSource = raw;
      }

      if (paginationSource != null) {
        final next = paginationSource!['next'] ?? paginationSource!['next_page'];
        if (next != null && next.toString().isNotEmpty) {
          hasMore = true;
        } else if (paginationSource!['count'] is int) {
          final count = paginationSource!['count'] as int;
          hasMore = page * pageSize < count;
        }
      }

      final items = list
          .whereType<Map<String, dynamic>>()
          .map(ProductoModel.fromJson)
          .toList();

      return ProductosPageResponse(items: items, hasMore: hasMore);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ProductoModel> createProducto(ProductoInputEntity input) async {
    try {
      final formData = FormData.fromMap({
        ...input.toJson(),
        if (input.fotoPath != null)
          'foto': await MultipartFile.fromFile(input.fotoPath!),
      });
      final response = await _dio.post<dynamic>(
        ApiPaths.productos,
        data: formData,
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return ProductoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ProductoModel> updateProducto(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch<dynamic>(
        ApiPaths.productoById(id),
        data: data,
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return ProductoModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
