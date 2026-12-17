import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/auth/user_scope.dart';
import '../../../core/constants/cambodia_data.dart';
import '../data/customer_profile.dart';

class DefaultProvinceNotifier extends Notifier<String> {
  static const _key = 'localbrand-province';

  @override
  String build() {
    _load();
    return cambodiaProvinces.first;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null && cambodiaProvinces.contains(saved)) {
      state = saved;
    }
  }

  Future<void> setProvince(String province) async {
    state = province;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, province);
  }
}

final defaultProvinceProvider =
    NotifierProvider<DefaultProvinceNotifier, String>(
      DefaultProvinceNotifier.new,
    );

class DefaultCarrierNotifier extends Notifier<ShippingCarrier> {
  static const _key = 'localbrand-carrier';

  @override
  ShippingCarrier build() {
    _load();
    return ShippingCarrier.vet;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'jnt') state = ShippingCarrier.jnt;
  }

  Future<void> setCarrier(ShippingCarrier carrier) async {
    state = carrier;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, carrier == ShippingCarrier.jnt ? 'jnt' : 'vet');
  }
}

final defaultCarrierProvider =
    NotifierProvider<DefaultCarrierNotifier, ShippingCarrier>(
      DefaultCarrierNotifier.new,
    );

class CustomerProfileNotifier extends Notifier<CustomerProfile> {
  static const _legacyKey = 'localbrand-profile';
  static const _prefix = 'localbrand_profile_v1_';

  String _activeScope = 'guest';

  @override
  CustomerProfile build() {
    final user = ref.watch(authStateProvider);
    final scope = resolveUserScope(user);
    _activeScope = scope;
    _load(scope, user);
    return const CustomerProfile();
  }

  Future<void> _load(String scope, BackendUser? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _activeScope != scope) return;

    final raw = await ScopedPersistence.readWithFallback(
      prefs: prefs,
      prefix: _prefix,
      primaryScope: scope,
      legacyKey: _legacyKey,
      user: user,
    );
    if (!ref.mounted || _activeScope != scope) return;
    CustomerProfile loaded = const CustomerProfile();
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        loaded = CustomerProfile.fromJson(map);
      } catch (_) {}
    }

    if (user != null) {
      final nextAvatar = loaded.avatar.isNotEmpty
          ? loaded.avatar
          : user.avatarUrl;
      final nextName = loaded.name.isNotEmpty ? loaded.name : user.name;
      final nextPhone = loaded.phone.isNotEmpty ? loaded.phone : user.phone;
      if (nextAvatar != loaded.avatar ||
          nextName != loaded.name ||
          nextPhone != loaded.phone) {
        loaded = loaded.copyWith(
          avatar: nextAvatar,
          name: nextName,
          phone: nextPhone,
        );
      }
    }

    state = loaded;
  }

  Future<void> save(CustomerProfile profile) async {
    state = profile;
    final scope = _activeScope;
    final payload = jsonEncode(profile.toJson());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_legacyKey, payload);
    await ScopedPersistence.writeWithBackup(
      prefs: prefs,
      prefix: _prefix,
      primaryScope: scope,
      value: payload,
    );

    if (ref.mounted && ref.read(authStateProvider) != null) {
      try {
        final updated = await ref
            .read(authServiceProvider)
            .updateProfile(
              name: profile.name,
              phone: profile.phone,
              avatarUrl: profile.avatar,
            );
        if (ref.mounted) {
          ref.read(authStateProvider.notifier).setUser(updated);
        }
      } catch (_) {
        // Offline / unit-test tolerance: local persistence already succeeded.
      }
    }
  }
}

final customerProfileProvider =
    NotifierProvider<CustomerProfileNotifier, CustomerProfile>(
      CustomerProfileNotifier.new,
    );

class BoolSettingNotifier extends Notifier<bool> {
  final String storageKey;
  final bool defaultValue;

  BoolSettingNotifier(this.storageKey, this.defaultValue);

  @override
  bool build() {
    _load();
    return defaultValue;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool(storageKey);
    if (saved != null) state = saved;
  }

  Future<void> setValue(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(storageKey, value);
  }
}

final promoAlertsProvider = NotifierProvider<BoolSettingNotifier, bool>(
  () => BoolSettingNotifier('localbrand-promo-alerts', true),
);

class CurrencyModeNotifier extends Notifier<CurrencyDisplayMode> {
  static const _key = 'localbrand-currency-mode';

  @override
  CurrencyDisplayMode build() {
    _load();
    return CurrencyDisplayMode.usd;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'khr') {
      state = CurrencyDisplayMode.khr;
    } else if (saved == 'usd') {
      state = CurrencyDisplayMode.usd;
    }
  }

  Future<void> setMode(CurrencyDisplayMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      mode == CurrencyDisplayMode.khr ? 'khr' : 'usd',
    );
  }
}

final currencyModeProvider =
    NotifierProvider<CurrencyModeNotifier, CurrencyDisplayMode>(
      CurrencyModeNotifier.new,
    );

final orderUpdatesProvider = NotifierProvider<BoolSettingNotifier, bool>(
  () => BoolSettingNotifier('localbrand-order-updates', true),
);

final smsAlertsProvider = NotifierProvider<BoolSettingNotifier, bool>(
  () => BoolSettingNotifier('localbrand-sms-alerts', false),
);

final biometricEnabledProvider = NotifierProvider<BoolSettingNotifier, bool>(
  () => BoolSettingNotifier('localbrand-biometric', false),
);
