import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../models/auth_tokens_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<void> register({
    required String password,
    required String confirmPassword,
    required String email,
    required String firstName,
    required String lastName,
    required String address,
    required String birthDate,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.authRegister,
        data: {
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'address': address,
          'birth_date': birthDate,
          'password': password,
          'confirm_password': confirmPassword,
        },
        options: Options(extra: {'skipAuth': true}),
      );

      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<AuthTokensModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.authLogin,
        data: {
          'email': email,
          'password': password,
        },
        options: Options(extra: {'skipAuth': true}),
      );

      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return AuthTokensModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<AuthTokensModel> refresh({required String refreshToken}) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.authRefresh,
        data: {'refresh': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );

      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return AuthTokensModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
