import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/auth/user_scope.dart';
import '../../../core/providers/app_providers.dart';
import '../data/stored_address.dart';

final addressesProvider =
    NotifierProvider<AddressesNotifier, List<StoredAddress>>(
      AddressesNotifier.new,
    );

class AddressesNotifier extends Notifier<List<StoredAddress>> {
  static const _legacyPrefsKey = 'stored_addresses_v1';
  static const _prefsKeyPrefix = 'stored_addresses_v1_';

  String _activeScope = 'guest';
  Future<void>? _pendingLoad;
  bool _loaded = false;
  bool _userClearedAll = false;

  @override
  List<StoredAddress> build() {
    ref.keepAlive();
    final user = ref.watch(authStateProvider);
    final scope = resolveUserScope(user);
    _activeScope = scope;
    _loaded = false;
    _userClearedAll = false;
    ref.listen<CustomerProfile>(customerProfileProvider, (_, next) {
      if (_loaded && state.isEmpty && !_userClearedAll) {
        _seedFromProfile(next, scope);
      }
    });
    _pendingLoad = _load(scope, user);
    return const [];
  }

  Future<void> _load(String scope, BackendUser? user) async {
    if (user != null) {
      try {
        final res = await ref
            .read(apiClientProvider)
            .get<Map<String, dynamic>>('/addresses');
        final listRaw = res.data?['addresses'];
        if (_activeScope == scope && listRaw is List) {
          final remoteList = listRaw
              .whereType<Map>()
              .map((e) => StoredAddress.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          if (remoteList.isNotEmpty) {
            _loaded = true;
            state = remoteList;
            final prefs = await SharedPreferences.getInstance();
            await ScopedPersistence.writeWithBackup(
              prefs: prefs,
              prefix: _prefsKeyPrefix,
              primaryScope: scope,
              value: jsonEncode(remoteList.map((e) => e.toJson()).toList()),
            );
            return;
          }
        }
      } catch (_) {
        // Fallback to local SharedPreferences
      }
    }

    final prefs = await SharedPreferences.getInstance();
    if (_activeScope != scope) return;

    final raw = await ScopedPersistence.readWithFallback(
      prefs: prefs,
      prefix: _prefsKeyPrefix,
      primaryScope: scope,
      legacyKey: _legacyPrefsKey,
      user: user,
    );

    if (_activeScope != scope) return;

    if (raw != null && raw.isNotEmpty) {
      try {
        final list = (jsonDecode(raw) as List)
            .whereType<Map>()
            .map((e) => StoredAddress.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (list.isNotEmpty) {
          _loaded = true;
          state = list;
          return;
        }
      } catch (_) {}
    }

    _loaded = true;
    await _seedFromProfile(ref.read(customerProfileProvider), scope);
  }

  Future<void> _seedFromProfile(CustomerProfile profile, String scope) async {
    if (_activeScope != scope || state.isNotEmpty || _userClearedAll) return;
    final currentUser = ref.read(authStateProvider);
    final province = ref.read(defaultProvinceProvider);
    if (profile.name.isNotEmpty && profile.address.isNotEmpty) {
      final initial = StoredAddress(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        label: 'ផ្ទះ (Home)',
        recipientName: profile.name.isNotEmpty
            ? profile.name
            : (currentUser?.displayName ?? ''),
        phone: profile.phone,
        province: province,
        district: profile.district,
        commune: '',
        village: '',
        streetAddress: profile.address,
        carrier: 'VET Express',
        isDefault: true,
      );
      if (_activeScope != scope) return;
      state = [initial];
      await _persist();
    } else {
      state = const [];
    }
  }

  Future<void> _persist() async {
    final payload = state.map((e) => e.toJson()).toList();
    final prefs = await SharedPreferences.getInstance();
    await ScopedPersistence.writeWithBackup(
      prefs: prefs,
      prefix: _prefsKeyPrefix,
      primaryScope: _activeScope,
      value: jsonEncode(payload),
    );
  }

  Future<void> saveAddress(StoredAddress address) async {
    await _pendingLoad;
    _userClearedAll = false;
    final exists = state.any((e) => e.id == address.id);
    var saved = address;
    if (ref.read(authStateProvider) != null) {
      try {
        final res = exists
            ? await ref.read(apiClientProvider).put<Map<String, dynamic>>(
                  '/addresses/${address.id}',
                  data: address.toJson(),
                )
            : await ref.read(apiClientProvider).post<Map<String, dynamic>>(
                  '/addresses',
                  data: address.toJson(),
                );
        final remote = res.data?['address'];
        if (remote is Map) {
          saved = StoredAddress.fromJson(Map<String, dynamic>.from(remote));
        }
      } catch (_) {}
    }

    var updated = exists
        ? state.map((e) => e.id == address.id ? saved : e).toList()
        : [...state, saved];

    if (saved.isDefault || updated.length == 1) {
      updated = updated
          .map((e) => e.copyWith(isDefault: e.id == saved.id))
          .toList();
      await _syncToProfile(saved);
    }
    state = updated;
    await _persist();
  }

  Future<void> setDefault(String id) async {
    await _pendingLoad;
    StoredAddress? target;
    state = state.map((e) {
      final isTarget = e.id == id;
      if (isTarget) target = e.copyWith(isDefault: true);
      return e.copyWith(isDefault: isTarget);
    }).toList();
    if (target != null) {
      await _syncToProfile(target!);
    }
    await _persist();
  }

  Future<void> deleteAddress(String id) async {
    await _pendingLoad;
    state = state.where((e) => e.id != id).toList();
    if (state.isEmpty) {
      _userClearedAll = true;
    } else if (!state.any((e) => e.isDefault)) {
      state = [state.first.copyWith(isDefault: true), ...state.skip(1)];
      await _syncToProfile(state.first);
    }
    await _persist();
  }

  Future<void> _syncToProfile(StoredAddress addr) async {
    final existing = ref.read(customerProfileProvider);
    await ref
        .read(customerProfileProvider.notifier)
        .save(
          existing.copyWith(
            name: addr.recipientName,
            phone: addr.phone,
            district: [
              addr.village,
              addr.commune,
              addr.district,
            ].where((s) => s.trim().isNotEmpty).join(', '),
            address: addr.streetAddress,
          ),
        );
    await ref.read(defaultProvinceProvider.notifier).setProvince(addr.province);
  }
}
