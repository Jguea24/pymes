import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../../domain/entities/tracking_input_entity.dart';
import '../models/tracking_model.dart';

class TrackingRemoteDataSource {
  TrackingRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<TrackingModel>> listTracking({String? driverId}) async {
    try {
      final response = await _dio.get<dynamic>(
        driverId != null && driverId.trim().isNotEmpty
            ? ApiPaths.trackingByRepartidor(driverId)
            : ApiPaths.tracking,
      );
      final list = ApiResponseParser.extractList(
        response.data,
        statusCode: response.statusCode,
      );
      return list
          .whereType<Map<String, dynamic>>()
          .map(TrackingModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<TrackingModel> createTracking(TrackingInputEntity input) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.tracking,
        data: input.toJson(),
      );
      return TrackingModel.fromJson(
        ApiResponseParser.extractMap(
          response.data,
          statusCode: response.statusCode,
        ),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
