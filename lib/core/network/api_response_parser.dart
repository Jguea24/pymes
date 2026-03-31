import '../errors/api_exception.dart';

class ApiResponseParser {
  ApiResponseParser._();

  static void throwIfApiError(dynamic raw, {int? statusCode}) {
    if (raw is Map<String, dynamic>) {
      final status = raw['status']?.toString().toLowerCase();
      if (status == 'error') {
        throw ApiException(
          message: (raw['message'] ?? 'Request failed').toString(),
          statusCode: statusCode,
          details: raw['data'],
        );
      }

      if (raw['ok'] == false) {
        throw ApiException(
          message: (raw['error'] ?? raw['message'] ?? 'Request failed').toString(),
          statusCode: statusCode,
          details: raw['details'],
        );
      }
    }
  }

  static Map<String, dynamic> extractMap(dynamic raw, {int? statusCode}) {
    throwIfApiError(raw, statusCode: statusCode);

    if (raw is Map<String, dynamic>) {
      final status = raw['status']?.toString().toLowerCase();
      if (status == 'success') {
        final data = raw['data'];
        if (data is Map<String, dynamic>) {
          return data;
        }
        return raw;
      }

      final data = raw['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }

      return raw;
    }

    throw ApiException(
      message: 'Formato de respuesta invalido: se esperaba un objeto',
      statusCode: statusCode,
      details: raw,
    );
  }

  static List<dynamic> extractList(dynamic raw, {int? statusCode}) {
    throwIfApiError(raw, statusCode: statusCode);

    if (raw is List<dynamic>) {
      return raw;
    }

    if (raw is Map<String, dynamic>) {
      final status = raw['status']?.toString().toLowerCase();
      if (status == 'success') {
        final data = raw['data'];
        if (data is List<dynamic>) {
          return data;
        }
        if (data is Map<String, dynamic>) {
          if (data['results'] is List<dynamic>) {
            return data['results'] as List<dynamic>;
          }
          if (data['items'] is List<dynamic>) {
            return data['items'] as List<dynamic>;
          }
        }
      }

      final data = raw['data'];
      if (data is List<dynamic>) {
        return data;
      }
      if (raw['results'] is List<dynamic>) {
        return raw['results'] as List<dynamic>;
      }
      if (data is Map<String, dynamic>) {
        if (data['results'] is List<dynamic>) {
          return data['results'] as List<dynamic>;
        }
        if (data['items'] is List<dynamic>) {
          return data['items'] as List<dynamic>;
        }
      }
    }

    return const [];
  }
}
