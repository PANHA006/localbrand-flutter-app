import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// គណនា Scope Key ថេរសម្រាប់អ្នកប្រើម្នាក់ៗ ដោយផ្ដល់អាទិភាពលើ `email`
/// (ព្រោះ `id` / `_id` រវាង `/auth/login`, `/auth/me`, និង `/auth/admin-login` អាចខុសគ្នា)។
String resolveUserScope(BackendUser? user) {
  if (user == null) return 'guest';
  final email = user.email.trim().toLowerCase();
  if (email.isNotEmpty) return email;
  final id = user.id.trim();
  if (id.isNotEmpty) return id;
  return 'guest';
}

/// បញ្ជី Key បម្រុងសម្រាប់ស្ដារទិន្នន័យចាស់ (តាម `user.id`, `guest`, ឬ legacy key)។
List<String> buildFallbackKeys({
  required String prefix,
  required String primaryScope,
  required String legacyKey,
  BackendUser? user,
}) {
  final keys = <String>[];
  if (user != null) {
    final id = user.id.trim();
    if (id.isNotEmpty && id != primaryScope) {
      keys.add('$prefix$id');
    }
  }
  if (primaryScope != 'guest') {
    keys.add('${prefix}guest');
  }
  keys.add(legacyKey);
  keys.add('${prefix}last_backup');
  return keys;
}

class ScopedPersistence {
  static const _secureStorage = FlutterSecureStorage();

  /// អានទិន្នន័យពី `SharedPreferences` (រួមទាំង Migrate ពី Key ចាស់)
  /// និង Fallback ទៅ `FlutterSecureStorage` បើចាំបាច់។
  static Future<String?> readWithFallback({
    required SharedPreferences prefs,
    required String prefix,
    required String primaryScope,
    required String legacyKey,
    BackendUser? user,
  }) async {
    final primaryKey = '$prefix$primaryScope';
    var raw = prefs.getString(primaryKey);
    if (raw != null && raw.isNotEmpty) return raw;

    for (final fallbackKey in buildFallbackKeys(
      prefix: prefix,
      primaryScope: primaryScope,
      legacyKey: legacyKey,
      user: user,
    )) {
      final candidate = prefs.getString(fallbackKey);
      if (candidate != null && candidate.isNotEmpty) {
        await prefs.setString(primaryKey, candidate);
        return candidate;
      }
    }

    if (_isWidgetTest()) return null;
    try {
      raw = await _secureStorage.read(key: 'backup_$primaryKey');
      if (raw != null && raw.isNotEmpty) {
        await prefs.setString(primaryKey, raw);
        return raw;
      }
    } catch (_) {
      // គ្មាន plugin channel ក្នុង unit test
    }

    return null;
  }

  /// រក្សាទុកទាំងក្នុង `SharedPreferences` (primary + last_backup) និង `FlutterSecureStorage`។
  static Future<void> writeWithBackup({
    required SharedPreferences prefs,
    required String prefix,
    required String primaryScope,
    required String value,
  }) async {
    final primaryKey = '$prefix$primaryScope';
    await prefs.setString(primaryKey, value);
    await prefs.setString('${prefix}last_backup', value);
    if (_isWidgetTest()) return;
    try {
      await _secureStorage.write(key: 'backup_$primaryKey', value: value);
    } catch (_) {
      // គ្មាន plugin channel ក្នុង unit test
    }
  }

  static bool _isWidgetTest() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }
}
