import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../models/delivery_point_model.dart';

class DeliveriesRemoteDataSource {
  DeliveriesRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<DeliveryPointModel>> getDeliveryPoints({required String routeId}) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiPaths.paradasPorRuta,
        queryParameters: {'ruta': routeId},
      );

      final list = ApiResponseParser.extractList(
        response.data,
        statusCode: response.statusCode,
      );
      return list
          .whereType<Map<String, dynamic>>()
          .map(DeliveryPointModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> updateStatus({
    required String deliveryPointId,
    required String status,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        ApiPaths.paradaById(deliveryPointId),
        data: {'estado': status},
      );
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> uploadDeliveryProof({
    required String deliveryPointId,
    required String status,
    String? imagePath,
    String? signaturePath,
    String? offlineId,
    bool syncedFromOffline = false,
    DateTime? deviceRecordedAt,
  }) async {
    try {
      final payload = <String, dynamic>{
        'estado': status,
        'offline_id': offlineId,
        'synced_from_offline': syncedFromOffline,
        'device_recorded_at': deviceRecordedAt?.toIso8601String(),
      };

      if (imagePath != null && imagePath.isNotEmpty) {
        payload['foto_entrega'] = await MultipartFile.fromFile(imagePath);
      }

      if (signaturePath != null && signaturePath.isNotEmpty) {
        payload['firma'] = await MultipartFile.fromFile(signaturePath);
      }

      final response = await _dio.patch<dynamic>(
        ApiPaths.paradaById(deliveryPointId),
        data: FormData.fromMap(payload),
        options: Options(contentType: 'multipart/form-data'),
      );

      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
