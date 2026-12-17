import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// រក្សា JWT និង profile ក្នុង secure storage។
///
/// ហេតុផលដែលរក្សា profile ដែរ៖ `GET /api/auth/me` មិនដំណើរការសម្រាប់
/// env-admin (backend ស្វែងរក `User.findById('env-admin')` → 500)។
/// ដូច្នេះត្រូវមាន cache ដើម្បី restore session បានត្រឹមត្រូវ។
class TokenStorage {
  static const _accessTokenKey = 'localbrand_access_token';
  static const _userProfileKey = 'localbrand_user_profile';

  final FlutterSecureStorage _storage;
  final bool _skipInWidgetTest;

  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage(),
      _skipInWidgetTest = storage == null && _isWidgetTest();

  static bool _isWidgetTest() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  Future<String?> readAccessToken() async {
    if (_skipInWidgetTest) return null;
    return _storage.read(key: _accessTokenKey);
  }

  Future<void> writeAccessToken(String token) async {
    if (_skipInWidgetTest) return;
    return _storage.write(key: _accessTokenKey, value: token);
  }

  Future<Map<String, dynamic>?> readUserProfile() async {
    if (_skipInWidgetTest) return null;
    final raw = await _storage.read(key: _userProfileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeUserProfile(Map<String, dynamic> profile) async {
    if (_skipInWidgetTest) return;
    return _storage.write(key: _userProfileKey, value: jsonEncode(profile));
  }

  /// លុបទាំង token និង profile។
  Future<void> clear() async {
    if (_skipInWidgetTest) return;
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userProfileKey);
  }
}
