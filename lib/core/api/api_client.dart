import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_events.dart';
import '../auth/token_storage.dart';
import '../config/app_config.dart';
import 'api_exception.dart';

/// HTTP client តែមួយគត់សម្រាប់ hosted Express API។
///
/// - Base URL មកពី [AppConfig.apiBaseUrl]
/// - ភ្ជាប់ Bearer token ដោយស្វ័យប្រវត្តិ (លើកលែង auth endpoints)
/// - 401 ជាមួយ token → លុប token + ជូនដំណឹង session ផុតកំណត់
class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;

  bool _handlingUnauthorized = false;

  ApiClient({Dio? dio, TokenStorage? tokenStorage})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: const {'Accept': 'application/json'},
            ),
          ),
      tokenStorage = tokenStorage ?? TokenStorage() {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_isAuthEndpoint(options.path)) {
            try {
              final token = await this.tokenStorage.readAccessToken();
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            } catch (_) {
              // secure storage អានមិនបាន (ឧ. platform channel) → បន្តដោយគ្មាន token
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          await _handleUnauthorized(error);
          handler.next(error);
        },
      ),
    );
  }

  /// Auth endpoints ត្រូវទទួល 401 ជាការបរាជ័យធម្មតា (password ខុស)
  /// មិនត្រូវរាប់ជា session ផុតកំណត់ទេ។
  static bool _isAuthEndpoint(String path) {
    return path.startsWith('/auth/login') ||
        path.startsWith('/auth/register') ||
        path.startsWith('/auth/admin-login');
  }

  Future<void> _handleUnauthorized(DioException error) async {
    if (error.response?.statusCode != 401) return;

    // បើ request មិនបានផ្ញើ token ទេ → មិនមែនបញ្ហា session
    final sentToken = error.requestOptions.headers['Authorization'] != null;
    if (!sentToken) return;
    if (_handlingUnauthorized) return;

    _handlingUnauthorized = true;
    try {
      await tokenStorage.clear();
      SessionEvents.instance.notifyUnauthorized();
    } finally {
      _handlingUnauthorized = false;
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return dio.get<T>(path, queryParameters: queryParameters);
  }

  Future<Response<T>> post<T>(String path, {Object? data}) {
    return dio.post<T>(path, data: data);
  }

  Future<Response<T>> put<T>(String path, {Object? data}) {
    return dio.put<T>(path, data: data);
  }

  Future<Response<T>> patch<T>(String path, {Object? data}) {
    return dio.patch<T>(path, data: data);
  }

  Future<Response<T>> delete<T>(String path, {Object? data}) {
    return dio.delete<T>(path, data: data);
  }

  /// បម្លែង error ណាមួយទៅ [ApiException]។
  ApiException toException(Object error) {
    if (error is ApiException) return error;

    if (error is DioException) {
      final response = error.response;
      final data = response?.data;

      var message = 'Unable to reach Localbrand server';
      if (data is Map && data['error'] is String) {
        message = data['error'] as String;
      } else if (error.message != null && error.message!.isNotEmpty) {
        message = error.message!;
      }

      return ApiException(
        message,
        statusCode: response?.statusCode,
        isNetworkError: response == null,
      );
    }

    return ApiException(error.toString());
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
