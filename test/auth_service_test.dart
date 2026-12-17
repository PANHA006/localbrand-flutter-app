import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/api/api_exception.dart';
import 'package:localbrand/core/auth/auth_service.dart';
import 'package:localbrand/core/auth/token_storage.dart';

/// TokenStorage ក្នុងអង្គចងចាំ — មិនប៉ះ platform channel។
class _FakeTokenStorage extends TokenStorage {
  String? _token;
  Map<String, dynamic>? _profile;

  @override
  Future<String?> readAccessToken() async => _token;

  @override
  Future<void> writeAccessToken(String token) async => _token = token;

  @override
  Future<Map<String, dynamic>?> readUserProfile() async => _profile;

  @override
  Future<void> writeUserProfile(Map<String, dynamic> profile) async =>
      _profile = profile;

  @override
  Future<void> clear() async {
    _token = null;
    _profile = null;
  }

  bool get isEmpty => _token == null && _profile == null;
}

/// Adapter ដែលឆ្លើយតបតាម handler ដែលកំណត់ក្នុងតេស្ត។
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, int status) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

({AuthService auth, _FakeTokenStorage storage, _FakeAdapter adapter}) _build(
  Future<ResponseBody> Function(RequestOptions options) handler,
) {
  final storage = _FakeTokenStorage();
  final adapter = _FakeAdapter(handler);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..httpClientAdapter = adapter;
  final apiClient = ApiClient(dio: dio, tokenStorage: storage);
  final auth = AuthService(apiClient: apiClient, tokenStorage: storage);
  return (auth: auth, storage: storage, adapter: adapter);
}

void main() {
  group('AuthService.signIn', () {
    test('persists token and profile from {token, user}', () async {
      final ctx = _build((options) async {
        expect(options.path, '/auth/login');
        expect(options.data['email'], 'sophea@example.com');
        return _json({
          'token': 'jwt-123',
          'user': {
            'id': 'mongo-user-1',
            'email': 'sophea@example.com',
            'name': 'Sophea',
            'role': 'customer',
          },
        }, 200);
      });

      final user = await ctx.auth.signIn(' Sophea@example.com ', 'password123');

      expect(user.id, 'mongo-user-1');
      expect(user.name, 'Sophea');
      expect(user.isAdmin, isFalse);
      expect(await ctx.storage.readAccessToken(), 'jwt-123');
      expect(
        (await ctx.storage.readUserProfile())?['email'],
        'sophea@example.com',
      );
    });

    test('throws ApiException with backend message on 401', () async {
      final ctx = _build(
        (options) async => _json({'error': 'Invalid email or password'}, 401),
      );

      expect(
        () => ctx.auth.signIn('a@b.com', 'wrongpass'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid email or password'),
        ),
      );
    });
  });

  group('AuthService.adminSignIn', () {
    test('parses {token, admin} response and marks role admin', () async {
      final ctx = _build((options) async {
        expect(options.path, '/auth/admin-login');
        return _json({
          'token': 'admin-jwt',
          'admin': {'email': 'admin@localbrand.com.kh', 'role': 'admin'},
        }, 200);
      });

      final user = await ctx.auth.adminSignIn(
        'admin@localbrand.com.kh',
        'secret123',
      );

      expect(user.email, 'admin@localbrand.com.kh');
      expect(user.role, 'admin');
      expect(user.isAdmin, isTrue);
      expect(await ctx.storage.readAccessToken(), 'admin-jwt');
      // មិនត្រូវហៅ /auth/me (env-admin ត្រឡប់ 500)
      expect(ctx.adapter.requests.length, 1);
    });

    test('rejects response without admin key', () async {
      final ctx = _build(
        (options) async => _json({
          'token': 'x',
          'user': {'id': '1', 'role': 'customer'},
        }, 200),
      );

      expect(
        () => ctx.auth.adminSignIn('a@b.com', 'secret123'),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('AuthService.register', () {
    test('sends name and password to /auth/register', () async {
      late RequestOptions captured;
      final ctx = _build((options) async {
        captured = options;
        return _json({
          'token': 'jwt-new',
          'user': {
            'id': 'u2',
            'email': 'new@example.com',
            'name': 'New',
            'role': 'customer',
          },
        }, 201);
      });

      final user = await ctx.auth.register(
        'new@example.com',
        'password123',
        displayName: 'New',
      );

      expect(captured.path, '/auth/register');
      expect(captured.data['email'], 'new@example.com');
      expect(captured.data['password'], 'password123');
      expect(captured.data['name'], 'New');
      expect(user.email, 'new@example.com');
    });
  });

  group('AuthService.restoreSession', () {
    test('returns null when no token stored', () async {
      final ctx = _build((options) async => _json({}, 200));
      expect(await ctx.auth.restoreSession(), isNull);
      expect(ctx.adapter.requests, isEmpty);
    });

    test('refreshes profile when /auth/me succeeds', () async {
      final ctx = _build((options) async {
        expect(options.path, '/auth/me');
        expect(options.headers['Authorization'], 'Bearer cached-jwt');
        return _json({
          'user': {
            '_id': 'mongo-id-9',
            'email': 'a@b.com',
            'name': 'Fresh Name',
            'role': 'customer',
          },
        }, 200);
      });

      await ctx.storage.writeAccessToken('cached-jwt');

      final user = await ctx.auth.restoreSession();

      expect(user?.id, 'mongo-id-9');
      expect(user?.name, 'Fresh Name');
    });

    test('falls back to cached profile when /auth/me returns 500', () async {
      final ctx = _build(
        (options) async => _json({'error': 'Cast to ObjectId failed'}, 500),
      );

      await ctx.storage.writeAccessToken('admin-jwt');
      await ctx.storage.writeUserProfile({
        'id': 'admin@localbrand.com.kh',
        'email': 'admin@localbrand.com.kh',
        'name': 'admin',
        'role': 'admin',
      });

      final user = await ctx.auth.restoreSession();

      expect(user?.isAdmin, isTrue);
      expect(await ctx.storage.readAccessToken(), 'admin-jwt');
    });

    test('clears storage when token is rejected with 401', () async {
      final ctx = _build(
        (options) async =>
            _json({'error': 'Invalid or expired session token'}, 401),
      );

      await ctx.storage.writeAccessToken('expired-jwt');
      await ctx.storage.writeUserProfile({'id': '1', 'role': 'customer'});

      expect(await ctx.auth.restoreSession(), isNull);
      expect(ctx.storage.isEmpty, isTrue);
    });
  });

  group('BackendUser.fromMap', () {
    test('reads id, falls back to _id', () {
      expect(BackendUser.fromMap({'id': 'a'}).id, 'a');
      expect(BackendUser.fromMap({'_id': 'b'}).id, 'b');
      expect(BackendUser.fromMap({}).id, '');
    });

    test('defaults role to customer', () {
      expect(BackendUser.fromMap({'id': '1'}).role, 'customer');
      expect(BackendUser.fromMap({'id': '1'}).isAdmin, isFalse);
    });

    test('displayName falls back to email when name is empty', () {
      final user = BackendUser.fromMap({
        'id': '1',
        'email': 'a@b.com',
        'name': '',
      });
      expect(user.displayName, 'a@b.com');
    });
  });
}
