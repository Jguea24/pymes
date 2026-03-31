import 'package:flutter/foundation.dart';

class Env {
  Env._();

  static const String _baseUrlFromDefine = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const bool _usePhysicalDevice = bool.fromEnvironment(
    'USE_PHYSICAL_DEVICE',
    defaultValue: false,
  );

  static const String _androidEmulatorBaseUrl = 'http://10.0.2.2:8000';
  static const String _webBaseUrl = 'http://127.0.0.1:8000';
  static const String _physicalDeviceBaseUrl = 'http://192.168.1.8:8000';

  static String get baseUrl {
    final overridden = _normalizeBaseUrl(_baseUrlFromDefine);
    if (overridden.isNotEmpty) {
      return overridden;
    }

    if (kIsWeb) {
      final host = Uri.base.host.trim();
      if (host.isEmpty || host == 'localhost' || host == '127.0.0.1') {
        return _webBaseUrl;
      }
      return 'http://$host:8000';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (_usePhysicalDevice) {
          return _physicalDeviceBaseUrl;
        }
        return _androidEmulatorBaseUrl;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
      case TargetPlatform.fuchsia:
        return _webBaseUrl;
    }
  }

  static String _normalizeBaseUrl(String value) {
    var normalized = value.trim();
    if (normalized.isEmpty) {
      return '';
    }

    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }

    if (normalized.endsWith('/api')) {
      normalized = normalized.substring(0, normalized.length - 4);
    }

    return normalized;
  }
}












