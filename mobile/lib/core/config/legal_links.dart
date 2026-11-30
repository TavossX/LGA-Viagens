import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

class LegalLinks {
  const LegalLinks._();

  static Uri get privacyPolicy => _uri('politica-de-privacidade.html');
  static Uri get termsOfUse => _uri('termos-de-uso.html');
  static Uri get cookies => _uri('politica-de-cookies.html');
  static Uri get refund => _uri('reembolso.html');
  static Uri get accessibility => _uri('acessibilidade.html');

  static Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }

  static Uri _uri(String file) =>
      Uri.parse('${AppConfig.legalBaseUrl}/$file');
}
