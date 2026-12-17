import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_exception.dart';
import 'package:localbrand/core/api/health_service.dart';
import 'package:localbrand/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('hosted fallback is HTTPS and never localhost', () {
      expect(AppConfig.kFallbackHostedBaseUrl.startsWith('https://'), isTrue);
      expect(AppConfig.kFallbackHostedBaseUrl.contains('localhost'), isFalse);
      expect(AppConfig.kFallbackHostedBaseUrl.contains('127.0.0.1'), isFalse);
      expect(AppConfig.kFallbackHostedBaseUrl.contains('10.0.2.2'), isFalse);
      expect(AppConfig.kFallbackHostedBaseUrl.endsWith('/api'), isTrue);
    });

    test('timeouts tolerate Render cold start', () {
      expect(AppConfig.connectTimeout.inSeconds, greaterThanOrEqualTo(60));
      expect(AppConfig.receiveTimeout.inSeconds, greaterThanOrEqualTo(60));
    });

    test('KHQR poll interval respects Bakong quota', () {
      expect(AppConfig.khqrPollInterval.inSeconds, greaterThanOrEqualTo(3));
    });

    test('debug builds resolve to a local backend', () {
      expect(AppConfig.isLocalBackend, isTrue);
    });

    test('resolveApiBaseUrl honors --dart-define=API_BASE_URL override', () {
      expect(
        AppConfig.resolveApiBaseUrl(
          envBaseUrl: 'https://custom.localbrand.kh/api///',
          isDebug: true,
          platform: TargetPlatform.android,
        ),
        'https://custom.localbrand.kh/api',
      );
      expect(
        AppConfig.resolveApiBaseUrl(
          envBaseUrl: '',
          isDebug: false,
          platform: TargetPlatform.android,
        ),
        AppConfig.kFallbackHostedBaseUrl,
      );
      expect(
        AppConfig.resolveApiBaseUrl(
          envBaseUrl: '',
          isDebug: true,
          platform: TargetPlatform.android,
        ),
        'http://10.0.2.2:5000/api',
      );
    });
  });

  group('ApiException', () {
    test('classifies 503 as database down and retryable', () {
      const error = ApiException('Database not connected', statusCode: 503);

      expect(error.isDbDown, isTrue);
      expect(error.canRetry, isTrue);
      expect(error.isUnauthorized, isFalse);
    });

    test('classifies 401 as unauthorized and not retryable', () {
      const error = ApiException('Invalid token', statusCode: 401);

      expect(error.isUnauthorized, isTrue);
      expect(error.canRetry, isFalse);
    });

    test('classifies 409 as conflict', () {
      const error = ApiException('just sold out', statusCode: 409);

      expect(error.isConflict, isTrue);
      expect(error.isValidationError, isFalse);
    });

    test('treats network failure as retryable', () {
      const error = ApiException(
        'Unable to reach server',
        isNetworkError: true,
      );

      expect(error.statusCode, isNull);
      expect(error.canRetry, isTrue);
    });

    test('toString returns backend message', () {
      const error = ApiException('Product #15 is no longer available');
      expect(error.toString(), 'Product #15 is no longer available');
    });
  });

  group('ApiHealth', () {
    test('parses connected backend response', () {
      final health = ApiHealth.fromMap({
        'ok': true,
        'service': 'localbrand-cambodia-api',
        'dbConnected': true,
        'dbState': 1,
        'dbError': null,
        'timestamp': '2026-12-11T12:00:00.000Z',
      });

      expect(health.reachable, isTrue);
      expect(health.dbConnected, isTrue);
      expect(health.isHealthy, isTrue);
      expect(health.service, 'localbrand-cambodia-api');
      expect(health.dbState, 1);
      expect(health.serverTime?.toUtc().year, 2026);
    });

    test('parses 503 response with database down', () {
      final health = ApiHealth.fromMap({
        'ok': false,
        'service': 'localbrand-cambodia-api',
        'dbConnected': false,
        'dbState': 0,
        'dbError': 'connection refused',
        'timestamp': '2026-12-11T12:00:00.000Z',
      });

      expect(health.reachable, isTrue);
      expect(health.dbConnected, isFalse);
      expect(health.isHealthy, isFalse);
      expect(health.dbError, 'connection refused');
    });

    test('unreachable constant reports unhealthy', () {
      const health = ApiHealth.unreachable();

      expect(health.reachable, isFalse);
      expect(health.dbConnected, isFalse);
      expect(health.isHealthy, isFalse);
    });
  });
}
