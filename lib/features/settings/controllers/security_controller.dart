import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../notifications/data/notification_models.dart';
import 'settings_controllers.dart';
import '../data/security_models.dart';

final securityProvider = NotifierProvider<SecurityNotifier, SecurityState>(
  SecurityNotifier.new,
);

class SecurityNotifier extends Notifier<SecurityState> {
  static const _prefsKeyPrefix = 'security_settings_v1_';

  String _activeScope = 'guest';
  Future<void>? _pendingLoad;

  String _keyForScope(String scope) => '$_prefsKeyPrefix$scope';

  @override
  SecurityState build() {
    final user = ref.watch(authStateProvider);
    final scope = (user != null && user.id.isNotEmpty) ? user.id : 'guest';
    _activeScope = scope;
    _pendingLoad = _load(scope);
    return const SecurityState();
  }

  Future<void> _load(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    if (_activeScope != scope) return;

    final raw = prefs.getString(_keyForScope(scope));
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic> && _activeScope == scope) {
          state = SecurityState.fromJson(decoded);
          return;
        }
      } catch (_) {}
    }

    if (_activeScope == scope) {
      state = const SecurityState();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyForScope(_activeScope),
      jsonEncode(state.toJson()),
    );
  }

  Future<void> toggleTwoFactor(bool enabled) async {
    await _pendingLoad;
    state = state.copyWith(twoFactorEnabled: enabled);
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_sec_2fa_${DateTime.now().millisecondsSinceEpoch}',
              category: NotificationCategory.security,
              period: NotificationPeriod.today,
              badgeKm: 'សុវត្ថិភាព',
              badgeEn: 'Security',
              titleKm: enabled
                  ? 'បានបើកដំណើរការ 2FA ដោយជោគជ័យ'
                  : 'បានបិទការផ្ទៀងផ្ទាត់ 2FA',
              titleEn: enabled ? '2FA Enabled' : '2FA Disabled',
              bodyKm: enabled
                  ? 'គណនី localbrand. របស់អ្នកត្រូវបានការពារដោយ 2FA។'
                  : 'សូមបើក 2FA ឡើងវិញដើម្បីសុវត្ថិភាពគណនី។',
              bodyEn: enabled
                  ? 'Your localbrand. account is now protected with 2FA.'
                  : 'Re-enable 2FA to keep your account secure.',
              timeLabelKm: 'ទើបតែធ្វើបច្ចុប្បន្នភាព',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'ពិនិត្យសុវត្ថិភាព →',
              ctaLabelEn: 'Review Security →',
              routeTarget: '/settings/security',
              colorHex: enabled ? 0xFF10B981 : 0xFFD97706,
            ),
            dedupeById: false,
          );
    }
  }

  Future<void> setTwoFactorMethod(TwoFactorMethod method) async {
    await _pendingLoad;
    state = state.copyWith(twoFactorMethod: method);
    await _persist();
  }

  Future<void> regenerateRecoveryCodes() async {
    await _pendingLoad;
    final rng = Random();
    final codes = List.generate(6, (_) {
      final a = 10 + rng.nextInt(89);
      final b = 1000 + rng.nextInt(8999);
      return 'BC$a-$b';
    });
    state = state.copyWith(recoveryCodes: codes);
    await _persist();
  }

  Future<void> markPasswordUpdated() async {
    await _pendingLoad;
    state = state.copyWith(lastPasswordUpdatedDays: 0);
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_sec_pw_${DateTime.now().millisecondsSinceEpoch}',
              category: NotificationCategory.security,
              period: NotificationPeriod.today,
              badgeKm: 'សុវត្ថិភាព',
              badgeEn: 'Security',
              titleKm: 'ពាក្យសម្ងាត់ត្រូវបានផ្លាស់ប្ដូរជោគជ័យ',
              titleEn: 'Password Updated Successfully',
              bodyKm: 'ពាក្យសម្ងាត់គណនី localbrand. របស់អ្នកត្រូវបានធ្វើបច្ចុប្បន្នភាព។',
              bodyEn: 'Your localbrand. account password was recently changed.',
              timeLabelKm: 'ទើបតែធ្វើបច្ចុប្បន្នភាព',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'ពិនិត្យសុវត្ថិភាព →',
              ctaLabelEn: 'Review Security →',
              routeTarget: '/settings/security',
              colorHex: 0xFF10B981,
            ),
            dedupeById: false,
          );
    }
  }

  Future<void> toggleFaceId(bool enabled) async {
    await _pendingLoad;
    state = state.copyWith(faceIdEnabled: enabled);
    await _persist();
    await ref.read(biometricEnabledProvider.notifier).setValue(enabled);
  }

  Future<void> toggleCheckoutVerification(bool enabled) async {
    await _pendingLoad;
    state = state.copyWith(checkoutVerificationEnabled: enabled);
    await _persist();
  }

  Future<void> signOutSession(String id) async {
    await _pendingLoad;
    state = state.copyWith(
      sessions: state.sessions.where((s) => s.id != id || s.isCurrent).toList(),
    );
    await _persist();
  }

  Future<void> signOutAllOtherSessions() async {
    await _pendingLoad;
    state = state.copyWith(
      sessions: state.sessions.where((s) => s.isCurrent).toList(),
    );
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_sec_sessions_${DateTime.now().millisecondsSinceEpoch}',
              category: NotificationCategory.security,
              period: NotificationPeriod.today,
              badgeKm: 'សុវត្ថិភាព',
              badgeEn: 'Security',
              titleKm: 'បានចាកចេញពីឧបករណ៍ផ្សេងទាំងអស់',
              titleEn: 'Signed Out All Other Devices',
              bodyKm: 'រាល់ឧបករណ៍ផ្សេងទៀតត្រូវបានដកសិទ្ធិចូលប្រើប្រាស់។',
              bodyEn: 'All other active sessions have been signed out.',
              timeLabelKm: 'ទើបតែធ្វើបច្ចុប្បន្នភាព',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'ពិនិត្យឧបករណ៍សកម្ម →',
              ctaLabelEn: 'Check Active Devices →',
              routeTarget: '/settings/security',
              colorHex: 0xFF10B981,
            ),
            dedupeById: false,
          );
    }
  }
}
