import '../../core/utils/json_reader.dart';

class AuthTokensModel {
  const AuthTokensModel({
    required this.accessToken,
    required this.refreshToken,
    this.user,
  });

  final String accessToken;
  final String refreshToken;
  final Map<String, dynamic>? user;

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    final nestedData = json['data'];
    final source = nestedData is Map<String, dynamic> ? nestedData : json;

    final tokensValue = source['tokens'];
    final tokenSource = tokensValue is Map<String, dynamic> ? tokensValue : source;

    final accessToken = JsonReader.asString(
      tokenSource,
      const ['access', 'access_token', 'token'],
      fallback: '',
    );
    final refreshToken = JsonReader.asString(
      tokenSource,
      const ['refresh', 'refresh_token'],
      fallback: '',
    );

    final userValue = source['user'];
    final user = userValue is Map<String, dynamic> ? userValue : null;

    if (accessToken.isEmpty || refreshToken.isEmpty) {
      throw const FormatException('Missing access/refresh token in response');
    }

    return AuthTokensModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: user,
    );
  }
}
