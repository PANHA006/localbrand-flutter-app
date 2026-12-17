import 'package:flutter/foundation.dart';

/// ការកំណត់កណ្តាលសម្រាប់ Flutter client។
///
/// Base URL ត្រូវផ្តល់តាម build flag:
/// `--dart-define=API_BASE_URL=https://<host>/api`
///
/// បើមិនផ្តល់:
/// - Debug  → local backend (emulator 10.0.2.2 / desktop 127.0.0.1)
/// - Release → [kFallbackHostedBaseUrl]
class AppConfig {
  AppConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _envGoogleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );

  /// Public Web OAuth Client ID (សុវត្ថិភាពសម្រាប់ client app; មិនមែន secret ទេ)។
  static const String kFallbackGoogleWebClientId =
      '939103237616-mhsneela1gk3ccgbf85qc2s515j5eeb3.apps.googleusercontent.com';

  static String get googleServerClientId => _envGoogleClientId.trim().isNotEmpty
      ? _envGoogleClientId.trim()
      : kFallbackGoogleWebClientId;

  /// Hosted Express backend ពិត (បានផ្ទៀងផ្ទាត់ 2026-12-11)។
  /// `GET /api/health` → 200, `dbConnected: true`, `GET /api/products` → 14 products,
  /// `source: "mongodb"`។ ឈ្មោះ service ក្នុង `render.yaml` គឺ `localbrand-cambodia`។
  static const String kFallbackHostedBaseUrl =
      'https://localbrand-cambodia.onrender.com/api';

  static const String _androidEmulatorUrl = 'http://10.0.2.2:5000/api';
  static const String _desktopLocalUrl = 'http://127.0.0.1:5000/api';

  /// Base URL ដែល ApiClient ត្រូវប្រើ។
  static String get apiBaseUrl => resolveApiBaseUrl(
    envBaseUrl: _envBaseUrl,
    isDebug: kDebugMode,
    platform: defaultTargetPlatform,
  );

  /// ផ្គុំ Base URL ពី `--dart-define=API_BASE_URL` ឬ fallback តាម platform។
  @visibleForTesting
  static String resolveApiBaseUrl({
    required String envBaseUrl,
    required bool isDebug,
    required TargetPlatform platform,
  }) {
    final fromEnv = envBaseUrl.trim();
    if (fromEnv.isNotEmpty) return _normalize(fromEnv);

    if (isDebug) {
      return platform == TargetPlatform.android
          ? _androidEmulatorUrl
          : _desktopLocalUrl;
    }
    return _normalize(kFallbackHostedBaseUrl);
  }

  /// ពិតបើកំពុងភ្ជាប់ local backend (មិនត្រូវប្រើក្នុង release)។
  static bool get isLocalBackend {
    final url = apiBaseUrl;
    return url.contains('10.0.2.2') ||
        url.contains('127.0.0.1') ||
        url.contains('localhost');
  }

  /// Render free tier អាច cold start ៣០–៦០ វិនាទី → timeout ត្រូវវែង។
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);

  /// ចន្លោះពេល poll អប្បបរមាសម្រាប់ KHQR (Bakong មាន daily quota)។
  static const Duration khqrPollInterval = Duration(seconds: 3);

  static String _normalize(String url) {
    var value = url.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }
}
