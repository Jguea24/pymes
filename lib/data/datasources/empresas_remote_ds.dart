import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../models/empresa_model.dart';

class EmpresasRemoteDataSource {
  EmpresasRemoteDataSource(this._dio);

  final Dio _dio;

  Future<EmpresaModel> getMe() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.empresasMe);
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return EmpresaModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
