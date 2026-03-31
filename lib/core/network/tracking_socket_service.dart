import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class TrackingSocketService {
  WebSocketChannel? _channel;

  bool get isConnected => _channel != null;

  Stream<dynamic>? get stream => _channel?.stream;

  void connect(String wsUrl) {
    _channel?.sink.close();
    _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
  }

  String buildWsUrl({
    required String apiBaseUrl,
    required String token,
  }) {
    final baseUri = Uri.parse(apiBaseUrl);
    final scheme = baseUri.scheme == 'https' ? 'wss' : 'ws';
    final port = baseUri.hasPort ? baseUri.port : null;

    return Uri(
      scheme: scheme,
      host: baseUri.host,
      port: port,
      path: '/ws/tracking/',
      queryParameters: {'token': token},
    ).toString();
  }

  void sendLocation({required double latitud, required double longitud}) {
    final payload = jsonEncode({
      'latitud': latitud,
      'longitud': longitud,
    });
    _channel?.sink.add(payload);
  }

  Future<void> disconnect() async {
    await _channel?.sink.close();
    _channel = null;
  }
}
