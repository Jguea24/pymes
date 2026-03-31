import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_paths.dart';
import 'api_response_parser.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.tokenStorage,
  });

  final Dio dio;
  final TokenStorage tokenStorage;

  Future<void>? _refreshTask;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra['skipAuth'] == true;
    if (!skipAuth) {
      final token = await tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final isUnauthorized = statusCode == 401;
    final requestOptions = err.requestOptions;
    final alreadyRetried = requestOptions.extra['retried'] == true;

    if (!isUnauthorized || alreadyRetried || _isAuthRequest(requestOptions.path)) {
      handler.next(err);
      return;
    }

    try {
      await _synchronizedRefresh();
      final newAccessToken = await tokenStorage.readAccessToken();
      if (newAccessToken == null || newAccessToken.isEmpty) {
        throw err;
      }

      final response = await _retryRequest(requestOptions, newAccessToken);
      handler.resolve(response);
    } catch (_) {
      await tokenStorage.clearTokens();
      handler.next(err);
    }
  }

  bool _isAuthRequest(String path) {
    final normalized = _stripLeadingSlash(path);
    final loginPath = _stripLeadingSlash(ApiPaths.authLogin);
    final registerPath = _stripLeadingSlash(ApiPaths.authRegister);
    final refreshPath = _stripLeadingSlash(ApiPaths.authRefresh);
    return normalized.contains(loginPath) ||
        normalized.contains(registerPath) ||
        normalized.contains(refreshPath);
  }

  String _stripLeadingSlash(String value) {
    return value.startsWith('/') ? value.substring(1) : value;
  }

  Future<Response<dynamic>> _retryRequest(
    RequestOptions requestOptions,
    String accessToken,
  ) {
    final headers = Map<String, dynamic>.from(requestOptions.headers);
    headers['Authorization'] = 'Bearer $accessToken';

    final options = Options(
      method: requestOptions.method,
      headers: headers,
      responseType: requestOptions.responseType,
      contentType: requestOptions.contentType,
      followRedirects: requestOptions.followRedirects,
      receiveDataWhenStatusError: requestOptions.receiveDataWhenStatusError,
      validateStatus: requestOptions.validateStatus,
      receiveTimeout: requestOptions.receiveTimeout,
      sendTimeout: requestOptions.sendTimeout,
      extra: <String, dynamic>{
        ...requestOptions.extra,
        'retried': true,
      },
      listFormat: requestOptions.listFormat,
    );

    return dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
      cancelToken: requestOptions.cancelToken,
      onReceiveProgress: requestOptions.onReceiveProgress,
      onSendProgress: requestOptions.onSendProgress,
    );
  }

  Future<void> _synchronizedRefresh() {
    if (_refreshTask != null) {
      return _refreshTask!;
    }

    _refreshTask = _refreshToken().whenComplete(() {
      _refreshTask = null;
    });

    return _refreshTask!;
  }

  Future<void> _refreshToken() async {
    final refreshToken = await tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiPaths.authRefresh),
        error: 'Missing refresh token',
      );
    }

    final response = await dio.post<dynamic>(
      ApiPaths.authRefresh,
      data: {'refresh': refreshToken},
      options: Options(extra: {'skipAuth': true}),
    );

    final data = ApiResponseParser.extractMap(
      response.data,
      statusCode: response.statusCode,
    );

    final nextAccess = data['access']?.toString();
    final nextRefresh = data['refresh']?.toString() ?? refreshToken;

    if (nextAccess == null || nextAccess.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiPaths.authRefresh),
        error: 'Missing access token in refresh response',
      );
    }

    await tokenStorage.saveTokens(
      accessToken: nextAccess,
      refreshToken: nextRefresh,
    );
  }
}

