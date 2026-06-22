import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static String get apiBaseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) {
      return configured;
    }
    return 'http://localhost:3000';
  }

  static const enableNetworkLogging = bool.fromEnvironment(
    'ENABLE_NETWORK_LOGGING',
    defaultValue: kDebugMode,
  );
}
