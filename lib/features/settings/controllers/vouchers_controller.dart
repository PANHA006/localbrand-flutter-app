import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/auth/user_scope.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../notifications/data/notification_models.dart';
import '../data/voucher_models.dart';

final vouchersProvider = NotifierProvider<VouchersNotifier, List<VoucherModel>>(
  VouchersNotifier.new,
);

class VouchersNotifier extends Notifier<List<VoucherModel>> {
  static const _legacyPrefsKey = 'vouchers_wallet_v1';
  static const _prefsKeyPrefix = 'vouchers_wallet_v1_';

  String _activeScope = 'guest';
  Future<void>? _pendingLoad;

  @override
  List<VoucherModel> build() {
    ref.keepAlive();
    final user = ref.watch(authStateProvider);
    final scope = resolveUserScope(user);
    _activeScope = scope;
    _pendingLoad = _load(scope, user);
    return VoucherModel.defaultVouchers;
  }

  Future<void> _load(String scope, BackendUser? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || _activeScope != scope) return;

    final raw = await ScopedPersistence.readWithFallback(
      prefs: prefs,
      prefix: _prefsKeyPrefix,
      primaryScope: scope,
      legacyKey: _legacyPrefsKey,
      user: user,
    );

    if (!ref.mounted || _activeScope != scope) return;

    if (raw != null && raw.isNotEmpty) {
      try {
        final list = (jsonDecode(raw) as List)
            .whereType<Map>()
            .map((e) => VoucherModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (list.isNotEmpty) {
          final hasTest010 = list.any((v) => v.code.toUpperCase() == 'TEST010');
          state = hasTest010 ? list : [VoucherModel.test010Voucher, ...list];
          return;
        }
      } catch (_) {}
    }

    // ផ្ដល់គូប៉ុងស្វាគមន៍ដោយស្វ័យប្រវត្តិសម្រាប់អ្នកប្រើថ្មី
    state = VoucherModel.defaultVouchers;
    await _persist();
  }

  Future<void> _persist() async {
    if (!ref.mounted) return;
    final snapshot = jsonEncode(state.map((e) => e.toJson()).toList());
    final scope = _activeScope;
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    await ScopedPersistence.writeWithBackup(
      prefs: prefs,
      prefix: _prefsKeyPrefix,
      primaryScope: scope,
      value: snapshot,
    );
  }

  /// បញ្ចូលកូដគូប៉ុងថ្មី (`LOCAL20`, `VIP50`, ឬកូដផ្ទាល់ខ្លួន) ចូលកាបូប។
  Future<bool> redeemCode(String rawCode) async {
    await _pendingLoad;
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) return false;
    if (state.any((v) => v.code.toUpperCase() == code)) {
      return false;
    }

    final voucher = switch (code) {
      'LOCAL20' => const VoucherModel(
        id: 'v-local20',
        code: 'LOCAL20',
        titleKm: 'បញ្ចុះតម្លៃ 20% ពិសេសប្រចាំហាង',
        titleEn: '20% Off Storewide Promo',
        descKm: 'ប្រើបានលើទំនិញថ្មីៗទាំងអស់',
        descEn: 'Valid on all new arrivals',
        discountBadge: '20%',
        subBadge: 'OFF',
        minSpendUsd: 20.0,
        expiryLabel: 'ផុតកំណត់៖ 31 មករា 2027',
        status: VoucherStatus.active,
        type: VoucherType.percent,
        colorHex: 0xFF7C3AED,
        termsKm:
            '• បញ្ចុះតម្លៃ 20% លើទំនិញគ្រប់ប្រភេទ\n• ការទិញអប្បបរមា \$20.00',
      ),
      'VIP50' => const VoucherModel(
        id: 'v-vip50',
        code: 'VIP50',
        titleKm: 'គូប៉ុង VIP បញ្ចុះតម្លៃ \$15.00',
        titleEn: 'VIP \$15.00 Off',
        descKm: 'សម្រាប់ការកុម្ម៉ង់ចាប់ពី \$50.00 ឡើងទៅ',
        descEn: 'For orders \$50.00 and above',
        discountBadge: '\$15.00',
        subBadge: 'VIP',
        minSpendUsd: 50.0,
        expiryLabel: 'ផុតកំណត់៖ 28 កុម្ភៈ 2027',
        status: VoucherStatus.active,
        type: VoucherType.fixedAmount,
        colorHex: 0xFF2563EB,
        termsKm: '• បញ្ចុះតម្លៃ \$15.00\n• ការទិញអប្បបរមា \$50.00',
      ),
      _ => VoucherModel(
        id: 'v-${DateTime.now().millisecondsSinceEpoch}',
        code: code,
        titleKm: 'គូប៉ុងពិសេស $code',
        titleEn: 'Special Voucher $code',
        descKm: 'បន្ថែមដោយជោគជ័យទៅក្នុងកាបូបគូប៉ុងរបស់អ្នក',
        descEn: 'Added to your rewards wallet',
        discountBadge: '10%',
        subBadge: 'OFF',
        minSpendUsd: 10.0,
        expiryLabel: 'ផុតកំណត់៖ 31 មករា 2027',
        status: VoucherStatus.active,
        type: VoucherType.percent,
        colorHex: 0xFF059669,
        termsKm: '• គូប៉ុងបន្ថែមដោយកូដ $code\n• ការទិញអប្បបរមា \$10.00',
      ),
    };

    state = [voucher, ...state];
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_voucher_${voucher.code}',
              category: NotificationCategory.promos,
              period: NotificationPeriod.today,
              badgeKm: 'គូប៉ុងថ្មី',
              badgeEn: 'New Voucher',
              titleKm: 'ទទួលបានគូប៉ុងថ្មី ${voucher.code}!',
              titleEn: 'Redeemed Voucher ${voucher.code}!',
              bodyKm: voucher.titleKm,
              bodyEn: voucher.titleEn,
              timeLabelKm: 'ទើបតែបន្ថែម',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'ចម្លងកូដ ${voucher.code}',
              ctaLabelEn: 'Copy ${voucher.code}',
              copyCode: voucher.code,
              colorHex: voucher.colorHex,
            ),
            dedupeById: false,
          );
    }
    return true;
  }

  /// ទទួលយកគូប៉ុង Blue+ VIP \$8.00 (ម្ដងគត់)។
  Future<bool> claimBluePlusVip() async {
    await _pendingLoad;
    if (state.any((v) => v.code == 'BLUEVIP8')) return false;

    const vipVoucher = VoucherModel(
      id: 'v-bluevip8',
      code: 'BLUEVIP8',
      titleKm: 'គូប៉ុងពិសេសសម្រាប់សមាជិក Blue+',
      titleEn: 'Blue+ VIP \$8.00 Bonus',
      descKm: 'ទទួលបានការបញ្ចុះតម្លៃ \$8.00 សម្រាប់ការទិញលើស \$45',
      descEn: '\$8.00 off orders above \$45.00',
      discountBadge: '\$8.00',
      subBadge: 'VIP',
      minSpendUsd: 45.0,
      expiryLabel: 'ផុតកំណត់៖ 28 កុម្ភៈ 2027',
      status: VoucherStatus.active,
      type: VoucherType.fixedAmount,
      colorHex: 0xFF6D28D9,
      termsKm: '• ផ្ដល់ជូនសម្រាប់សមាជិក Blue+ ប៉ុណ្ណោះ\n• បញ្ចុះតម្លៃ \$8.00 ពេលទិញចាប់ពី \$45.00',
    );
    state = [vipVoucher, ...state];
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            const AppNotificationModel(
              id: 'real_voucher_BLUEVIP8',
              category: NotificationCategory.promos,
              period: NotificationPeriod.today,
              badgeKm: 'Blue+ VIP',
              badgeEn: 'Blue+ VIP',
              titleKm: 'ទទួលបានគូប៉ុង Blue+ VIP \$8.00!',
              titleEn: 'Claimed Blue+ VIP \$8.00 Voucher!',
              bodyKm: 'ប្រើកូដ BLUEVIP8 សម្រាប់ការទិញចាប់ពី \$45.00',
              bodyEn: 'Use code BLUEVIP8 on orders \$45.00+',
              timeLabelKm: 'ទើបតែបន្ថែម',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'ចម្លងកូដ BLUEVIP8',
              ctaLabelEn: 'Copy BLUEVIP8',
              copyCode: 'BLUEVIP8',
              colorHex: 0xFF6D28D9,
            ),
            dedupeById: false,
          );
    }
    return true;
  }
}
