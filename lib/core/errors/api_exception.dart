import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  final String message;
  final int? statusCode;
  final dynamic details;

  factory ApiException.fromDioException(DioException error) {
    final responseData = error.response?.data;
    final statusCode = error.response?.statusCode;

    String resolvedMessage = _messageFromDio(error);
    dynamic resolvedDetails;

    if (responseData is Map<String, dynamic>) {
      final status = responseData['status']?.toString().toLowerCase();
      if (status == 'error') {
        resolvedMessage =
            (responseData['message'] ?? responseData['error'] ?? resolvedMessage)
                .toString();
        resolvedDetails = responseData['data'] ?? responseData['details'];
      } else if (responseData['ok'] == false) {
        resolvedMessage =
            (responseData['error'] ?? responseData['message'] ?? resolvedMessage)
                .toString();
        resolvedDetails = responseData['details'];
      } else {
        final apiMessage = responseData['error']?.toString();
        final fallback = responseData['message']?.toString();
        final validationMessage = _firstValidationMessage(responseData);
        resolvedMessage =
            apiMessage ?? fallback ?? validationMessage ?? resolvedMessage;
        resolvedDetails = responseData['details'] ??
            responseData['errors'] ??
            responseData['data'] ??
            _extractValidationDetails(responseData);
      }
    }

    return ApiException(
      message: resolvedMessage,
      statusCode: statusCode,
      details: resolvedDetails,
    );
  }

  static String _messageFromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Tiempo de espera agotado. Revisa tu conexion.';
      case DioExceptionType.connectionError:
        if (_isLikelyWebCorsError(error)) {
          return 'No se pudo conectar desde navegador. Posible CORS o URL de API incorrecta.';
        }
        return 'No se pudo conectar al servidor.';
      case DioExceptionType.cancel:
        return 'Solicitud cancelada.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        if (_isLikelyWebCorsError(error)) {
          return 'Bloqueado por navegador (CORS) o sin acceso al backend.';
        }
        return error.message ?? 'Error de red inesperado';
    }
  }

  static bool _isLikelyWebCorsError(DioException error) {
    if (!kIsWeb) {
      return false;
    }

    final message = error.message?.toLowerCase() ?? '';
    final noStatus = error.response?.statusCode == null;
    return noStatus &&
        (message.contains('xmlhttprequest') ||
            message.contains('network') ||
            message.contains('failed to fetch'));
  }

  static String? _firstValidationMessage(Map<String, dynamic> map) {
    for (final entry in map.entries) {
      final key = entry.key;
      if (key == 'ok' || key == 'data' || key == 'details' || key == 'status') {
        continue;
      }

      final value = entry.value;
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  static Map<String, dynamic>? _extractValidationDetails(
    Map<String, dynamic> map,
  ) {
    final details = <String, dynamic>{};

    for (final entry in map.entries) {
      final key = entry.key;
      if (key == 'ok' ||
          key == 'data' ||
          key == 'details' ||
          key == 'error' ||
          key == 'message' ||
          key == 'status') {
        continue;
      }

      final value = entry.value;
      if (value == null) {
        continue;
      }

      if (value is String && value.trim().isEmpty) {
        continue;
      }

      if (value is List && value.isEmpty) {
        continue;
      }

      details[key] = value;
    }

    if (details.isEmpty) {
      return null;
    }

    return details;
  }

  @override
  String toString() {
    return 'ApiException(statusCode: $statusCode, message: $message, details: $details)';
  }
}
