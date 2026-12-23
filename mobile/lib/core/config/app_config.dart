import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _productionBaseUrl =
      'https://lga-api-310381028958.southamerica-east1.run.app';

  static String get apiBaseUrl {
    if (_definedBaseUrl.isNotEmpty) {
      return _definedBaseUrl;
    }

    if (kReleaseMode) {
      return _productionBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:5062';
    }

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:5062',
      _ => 'http://localhost:5062',
    };
  }

  static String get legalBaseUrl => '${apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/legal';
}
