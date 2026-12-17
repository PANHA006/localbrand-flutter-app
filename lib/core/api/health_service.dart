import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// ស្ថានភាព hosted backend ពី `GET /api/health`។
class ApiHealth {
  /// API ឆ្លើយតបបាន (ទោះ DB ដាច់)។
  final bool reachable;

  /// DB ភ្ជាប់បាន (backend ត្រឡប់ `dbConnected`)។
  final bool dbConnected;

  final String? service;
  final int? dbState;
  final String? dbError;
  final DateTime? serverTime;

  const ApiHealth({
    required this.reachable,
    required this.dbConnected,
    this.service,
    this.dbState,
    this.dbError,
    this.serverTime,
  });

  /// គ្មានការឆ្លើយតបទាល់តែសោះ (DNS/TLS/offline/cold start timeout)។
  const ApiHealth.unreachable()
    : reachable = false,
      dbConnected = false,
      service = null,
      dbState = null,
      dbError = null,
      serverTime = null;

  bool get isHealthy => reachable && dbConnected;

  factory ApiHealth.fromMap(Map<String, dynamic> map) {
    return ApiHealth(
      reachable: true,
      dbConnected: map['dbConnected'] == true,
      service: map['service']?.toString(),
      dbState: (map['dbState'] as num?)?.toInt(),
      dbError: map['dbError']?.toString(),
      serverTime: DateTime.tryParse(map['timestamp']?.toString() ?? ''),
    );
  }
}

class HealthService {
  final ApiClient apiClient;

  HealthService(this.apiClient);

  /// មិន throw — ត្រឡប់ [ApiHealth.unreachable] បើភ្ជាប់មិនបាន។
  Future<ApiHealth> check() async {
    try {
      final response = await apiClient.dio.get<Map<String, dynamic>>(
        '/health',
        // 503 = DB ដាច់ ប៉ុន្តែ API នៅរស់ → ត្រូវអាន response ដែរ
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      final data = response.data;
      if (data == null) return const ApiHealth.unreachable();
      return ApiHealth.fromMap(data);
    } catch (_) {
      return const ApiHealth.unreachable();
    }
  }
}

final healthServiceProvider = Provider<HealthService>(
  (ref) => HealthService(ref.watch(apiClientProvider)),
);

/// ហៅពេល app start និងពេលអ្នកប្រើចុច retry។
final apiHealthProvider = FutureProvider<ApiHealth>(
  (ref) => ref.watch(healthServiceProvider).check(),
);
