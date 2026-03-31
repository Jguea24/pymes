import 'package:dio/dio.dart';

import '../../core/errors/api_exception.dart';
import '../../core/network/api_paths.dart';
import '../../core/network/api_response_parser.dart';
import '../../domain/entities/usuario_input_entity.dart';
import '../models/usuario_model.dart';

class UsuariosRemoteDataSource {
  UsuariosRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<UsuarioModel>> listUsuarios() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.usuarios);
      final list = ApiResponseParser.extractList(
        response.data,
        statusCode: response.statusCode,
      );
      return list
          .whereType<Map<String, dynamic>>()
          .map(UsuarioModel.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UsuarioModel> createUsuario(UsuarioInputEntity input) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiPaths.usuarios,
        data: input.toJson(),
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return UsuarioModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UsuarioModel> getUsuario(String id) async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.usuarioById(id));
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return UsuarioModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UsuarioModel> updateUsuario(String id, UsuarioInputEntity input) async {
    try {
      final payload = input.toJson();
      final data = input.hasFoto
          ? await _buildFormData(input, payload)
          : payload;
      final response = await _dio.patch<dynamic>(
        ApiPaths.usuarioById(id),
        data: data,
        options:
            input.hasFoto ? Options(contentType: 'multipart/form-data') : null,
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return UsuarioModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteUsuario(String id) async {
    try {
      final response = await _dio.delete<dynamic>(ApiPaths.usuarioById(id));
      ApiResponseParser.throwIfApiError(
        response.data,
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UsuarioModel> getMe() async {
    try {
      final response = await _dio.get<dynamic>(ApiPaths.usuariosMe);
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return UsuarioModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<UsuarioModel> updateMe(UsuarioInputEntity input) async {
    try {
      final payload = input.toJson();
      final data = input.hasFoto
          ? await _buildFormData(input, payload)
          : payload;
      final response = await _dio.patch<dynamic>(
        ApiPaths.usuariosMe,
        data: data,
        options:
            input.hasFoto ? Options(contentType: 'multipart/form-data') : null,
      );
      final map = ApiResponseParser.extractMap(
        response.data,
        statusCode: response.statusCode,
      );
      return UsuarioModel.fromJson(map);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<FormData> _buildFormData(
    UsuarioInputEntity input,
    Map<String, dynamic> payload,
  ) async {
    final form = Map<String, dynamic>.from(payload);
    if (input.fotoBytes != null && input.fotoBytes!.isNotEmpty) {
      final name = (input.fotoName != null && input.fotoName!.trim().isNotEmpty)
          ? input.fotoName!.trim()
          : 'foto.jpg';
      form['foto'] = MultipartFile.fromBytes(
        input.fotoBytes!,
        filename: name,
      );
    } else if (input.fotoPath != null && input.fotoPath!.trim().isNotEmpty) {
      form['foto'] = await MultipartFile.fromFile(
        input.fotoPath!,
        filename: input.fotoName,
      );
    }
    return FormData.fromMap(form);
  }
}
