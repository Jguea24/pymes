import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../../domain/entities/delivery_proof_input_entity.dart';
import '../models/delivery_point_model.dart';

class DeliveriesRemoteDataSource {
  DeliveriesRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<DeliveryPointModel>> getDeliveryPoints({required int routeId}) async {
    try {
      final response = await _dio.get<dynamic>(
        ApiPaths.deliveryPoints,
        queryParameters: {'route': routeId},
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
    required int deliveryPointId,
    required String status,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(
        ApiPaths.deliveryPointUpdateStatus(deliveryPointId),
        data: {'status': status},
      );
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> uploadDeliveryProof(DeliveryProofInputEntity input) async {
    try {
      final payload = <String, dynamic>{
        'delivery_point': input.deliveryPointId,
        'status': input.status,
        'offline_id': input.offlineId,
        'synced_from_offline': input.syncedFromOffline,
        'device_recorded_at': input.deviceRecordedAt?.toIso8601String(),
      };

      if (input.imagePath != null && input.imagePath!.isNotEmpty) {
        payload['image'] = await MultipartFile.fromFile(input.imagePath!);
      }

      if (input.signaturePath != null && input.signaturePath!.isNotEmpty) {
        payload['signature'] = await MultipartFile.fromFile(input.signaturePath!);
      }

      final formData = FormData.fromMap(payload);

      final response = await _dio.post<dynamic>(
        ApiPaths.deliveryProofs,
        data: formData,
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
