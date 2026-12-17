import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../config/app_config.dart';
import 'session_events.dart';
import 'token_storage.dart';

/// អ្នកប្រើដែលបាន login (ពី MongoDB តាម `/api/auth/*`)។
class BackendUser {
  final String id;
  final String email;
  final String name;
  final String phone;
  final String avatarUrl;
  final String role;

  const BackendUser({
    required this.id,
    required this.email,
    required this.name,
    this.phone = '',
    this.avatarUrl = '',
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  String get displayName => name.isNotEmpty ? name : email;

  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'name': name,
    'phone': phone,
    'avatarUrl': avatarUrl,
    'role': role,
  };

  /// ត្រូវអាន `id` ឬ `_id` ព្រោះ `/auth/me` ត្រឡប់ `_id`។
  factory BackendUser.fromMap(Map<String, dynamic> map) {
    return BackendUser(
      id: (map['id'] ?? map['_id'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      avatarUrl: (map['avatarUrl'] ?? '').toString(),
      role: (map['role'] ?? 'customer').toString(),
    );
  }
}

/// ហៅ hosted `/api/auth/*` តែម្តងគត់។
class AuthService {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;
  final Future<String?> Function()? googleIdTokenFetcher;

  AuthService({
    required this.apiClient,
    TokenStorage? tokenStorage,
    this.googleIdTokenFetcher,
  }) : tokenStorage = tokenStorage ?? apiClient.tokenStorage;

  /// ចូលគណនីអតិថិជន → `{ token, user }`។
  Future<BackendUser> signIn(String email, String password) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      final data = response.data ?? const <String, dynamic>{};
      final token = data['token']?.toString();
      final userData = data['user'];

      if (token == null || token.isEmpty || userData is! Map) {
        throw const ApiException('Invalid authentication response');
      }

      return await _persist(
        token: token,
        user: BackendUser.fromMap(Map<String, dynamic>.from(userData)),
      );
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// ចុះឈ្មោះ → `{ token, user }`។
  /// Backend ទាមទារ password ≥ ៨ តួ និង email មាន `@`។
  Future<BackendUser> register(
    String email,
    String password, {
    String? displayName,
    String? phone,
  }) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'email': email.trim().toLowerCase(),
          'password': password,
          'name': displayName?.trim() ?? '',
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final token = data['token']?.toString();
      final userData = data['user'];

      if (token == null || token.isEmpty || userData is! Map) {
        throw const ApiException('Invalid authentication response');
      }

      return await _persist(
        token: token,
        user: BackendUser.fromMap(Map<String, dynamic>.from(userData)),
      );
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// ចូលជា admin → backend ត្រឡប់ `{ token, admin: { email, role } }`
  /// (key `admin` មិនមែន `user`)។
  Future<BackendUser> adminSignIn(String email, String password) async {
    try {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/auth/admin-login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      final data = response.data ?? const <String, dynamic>{};
      final token = data['token']?.toString();
      final adminData = data['admin'];

      if (token == null || token.isEmpty || adminData is! Map) {
        throw const ApiException('Invalid admin authentication response');
      }

      final admin = Map<String, dynamic>.from(adminData);
      final adminEmail = (admin['email'] ?? email).toString();

      // មិនហៅ `/auth/me` ទេ — env-admin ធ្វើឲ្យ backend ត្រឡប់ 500
      return await _persist(
        token: token,
        user: BackendUser(
          id: adminEmail,
          email: adminEmail,
          name: adminEmail.split('@').first,
          role: (admin['role'] ?? 'admin').toString(),
        ),
      );
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// ស្តារ session ពី secure storage។
  ///
  /// - គ្មាន token → `null`
  /// - `/auth/me` ជោគជ័យ → profile ថ្មី
  /// - 401 → លុប token + `null`
  /// - 500/network → ប្រើ profile cache (offline tolerance)
  Future<BackendUser?> restoreSession() async {
    final token = await tokenStorage.readAccessToken();
    if (token == null || token.isEmpty) return null;

    final cached = await tokenStorage.readUserProfile();
    final cachedUser = cached == null ? null : BackendUser.fromMap(cached);

    try {
      final response = await apiClient.get<Map<String, dynamic>>('/auth/me');
      final data = response.data;
      final userData = data?['user'];
      if (userData is Map) {
        final user = BackendUser.fromMap(Map<String, dynamic>.from(userData));
        await tokenStorage.writeUserProfile(user.toMap());
        return user;
      }
      return cachedUser;
    } catch (error) {
      final apiError = apiClient.toException(error);
      if (apiError.isUnauthorized) {
        await tokenStorage.clear();
        return null;
      }
      // 500 (env-admin) ឬ network → បន្តប្រើ cache
      return cachedUser;
    }
  }

  /// ចូល ឬចុះឈ្មោះដោយស្វ័យប្រវត្តិតាម Google Account → `{ token, user }`។
  /// ត្រឡប់ `null` ប្រសិនបើអ្នកប្រើបិទផ្ទាំងជ្រើសគណនី Google។
  Future<BackendUser?> signInWithGoogle() async {
    try {
      String? idToken;
      String? accessToken;

      if (googleIdTokenFetcher != null) {
        idToken = await googleIdTokenFetcher!();
        if (idToken == null || idToken.isEmpty) return null;
      } else {
        final tokens = await _defaultFetchGoogleTokens();
        if (tokens == null) return null;
        idToken = tokens.idToken;
        accessToken = tokens.accessToken;
      }

      final response = await apiClient.post<Map<String, dynamic>>(
        '/auth/google',
        data: {
          if (idToken != null && idToken.isNotEmpty) 'idToken': idToken,
          if (accessToken != null && accessToken.isNotEmpty)
            'accessToken': accessToken,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final token = data['token']?.toString();
      final userData = data['user'];

      if (token == null || token.isEmpty || userData is! Map) {
        throw const ApiException('Invalid authentication response');
      }

      return await _persist(
        token: token,
        user: BackendUser.fromMap(Map<String, dynamic>.from(userData)),
      );
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  GoogleSignIn _createGoogleSignIn() {
    final clientId = AppConfig.googleServerClientId;
    return GoogleSignIn(
      scopes: const ['email', 'profile'],
      clientId: kIsWeb ? clientId : null,
      serverClientId: kIsWeb ? null : clientId,
    );
  }

  Future<({String? idToken, String? accessToken})?>
  _defaultFetchGoogleTokens() async {
    final googleSignIn = _createGoogleSignIn();
    final account = await googleSignIn.signIn();
    if (account == null) return null;
    final auth = await account.authentication;
    final idToken = auth.idToken;
    final accessToken = auth.accessToken;
    if ((idToken == null || idToken.isEmpty) &&
        (accessToken == null || accessToken.isEmpty)) {
      throw const ApiException(
        'Google Sign-In did not return a valid token. Check GOOGLE_CLIENT_ID.',
      );
    }
    return (idToken: idToken, accessToken: accessToken);
  }

  Future<BackendUser> updateProfile({
    String? name,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final response = await apiClient.dio.patch<Map<String, dynamic>>(
        '/auth/me',
        data: {'name': ?name, 'phone': ?phone, 'avatarUrl': ?avatarUrl},
      );
      final data = response.data ?? const <String, dynamic>{};
      final userData = data['user'];
      if (userData is! Map) {
        throw const ApiException('Invalid profile response');
      }
      final user = BackendUser.fromMap(Map<String, dynamic>.from(userData));
      await tokenStorage.writeUserProfile(user.toMap());
      return user;
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  Future<void> signOut() async {
    try {
      await apiClient.post<Map<String, dynamic>>('/auth/logout');
    } catch (_) {
      // Local logout នៅតែត្រឹមត្រូវ ទោះ backend មិនអាចទាក់ទងបាន
    }
    try {
      await _createGoogleSignIn().signOut();
    } catch (_) {
      // Ignore on unsupported platforms or tests without plugin channel
    }
    await tokenStorage.clear();
  }

  Future<BackendUser> _persist({
    required String token,
    required BackendUser user,
  }) async {
    await tokenStorage.writeAccessToken(token);
    await tokenStorage.writeUserProfile(user.toMap());
    return user;
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthService(
    apiClient: apiClient,
    tokenStorage: apiClient.tokenStorage,
  );
});

class AuthRestoringNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notifyDone() => state++;
}

final authRestoringProvider = NotifierProvider<AuthRestoringNotifier, int>(
  AuthRestoringNotifier.new,
);

class AuthSessionNotifier extends Notifier<BackendUser?> {
  bool _isRestoring = false;

  bool get isRestoring => _isRestoring;

  @override
  BackendUser? build() {
    SessionEvents.instance.addUnauthorizedListener(_onUnauthorized);
    ref.onDispose(
      () => SessionEvents.instance.removeUnauthorizedListener(_onUnauthorized),
    );
    _isRestoring = true;
    _restore();
    return null;
  }

  /// ApiClient ហៅពេល token ត្រូវច្រានចោល (401) → លុប session ក្នុង UI។
  void _onUnauthorized() {
    if (state != null) state = null;
  }

  Future<void> _restore() async {
    try {
      final user = await ref.read(authServiceProvider).restoreSession();
      if (!ref.mounted) return;
      if (user != null) state = user;
    } catch (_) {
      // គ្មាន plugin channel ក្នុង unit test ឬ secure storage មិនអាចអានបាន
    } finally {
      _isRestoring = false;
      if (ref.mounted) {
        ref.read(authRestoringProvider.notifier).notifyDone();
      }
    }
  }

  void setUser(BackendUser? user) {
    state = user;
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
    state = null;
  }
}

final authStateProvider = NotifierProvider<AuthSessionNotifier, BackendUser?>(
  AuthSessionNotifier.new,
);

/// ពិតបើអ្នកប្រើបច្ចុប្បន្នជា admin។ UI guard ប្រើតម្លៃនេះ;
/// backend `requireAdmin` នៅតែជាអ្នកសម្រេចចុងក្រោយ។
final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider)?.isAdmin ?? false;
});

final isSignedInProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider) != null;
});
