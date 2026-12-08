import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static const appName = 'My Flutter App';
  static String get baseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;
    final url = Uri.parse(dotenv.env['BASE_URL'] ?? '');
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        env == 'development' &&
        url.host == 'localhost') {
      return url.replace(host: '10.0.2.2').toString();
    }
    return url.toString();
  }

  static String get googleServerClientId {
    const override = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
    return override.isNotEmpty
        ? override
        : dotenv.env['GOOGLE_SERVER_CLIENT_ID'] ?? '';
  }

  static String get env => dotenv.env['ENV'] ?? 'development';
  static bool get isProd => env == 'production';

  static const connectTimeout = Duration(seconds: 20);
  static const receiveTimeout = Duration(seconds: 20);
}
