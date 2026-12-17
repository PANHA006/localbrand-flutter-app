import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/auth/user_scope.dart';
import '../../orders/order_repository.dart';
import '../../products/product_model.dart';
import '../data/notification_models.dart';

class NotificationsState {
  final List<AppNotificationModel> items;
  final Set<String> dismissedIds;
  final bool ordersEnabled;
  final bool promosEnabled;
  final bool wishlistEnabled;
  final bool securityEnabled;

  const NotificationsState({
    this.items = AppNotificationModel.defaultNotifications,
    this.dismissedIds = const <String>{},
    this.ordersEnabled = true,
    this.promosEnabled = true,
    this.wishlistEnabled = true,
    this.securityEnabled = true,
  });

  int get unreadCount => items.where((e) => !e.isRead).length;

  bool isCategoryEnabled(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.orders:
        return ordersEnabled;
      case NotificationCategory.promos:
      case NotificationCategory.rewards:
        return promosEnabled;
      case NotificationCategory.wishlist:
        return wishlistEnabled;
      case NotificationCategory.security:
        return securityEnabled;
    }
  }

  NotificationsState copyWith({
    List<AppNotificationModel>? items,
    Set<String>? dismissedIds,
    bool? ordersEnabled,
    bool? promosEnabled,
    bool? wishlistEnabled,
    bool? securityEnabled,
  }) => NotificationsState(
    items: items ?? this.items,
    dismissedIds: dismissedIds ?? this.dismissedIds,
    ordersEnabled: ordersEnabled ?? this.ordersEnabled,
    promosEnabled: promosEnabled ?? this.promosEnabled,
    wishlistEnabled: wishlistEnabled ?? this.wishlistEnabled,
    securityEnabled: securityEnabled ?? this.securityEnabled,
  );

  factory NotificationsState.fromJson(Map<String, dynamic> json) {
    final rawItems =
        (json['items'] as List?)
            ?.whereType<Map>()
            .map(
              (e) =>
                  AppNotificationModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList() ??
        AppNotificationModel.defaultNotifications;
    final rawDismissed =
        (json['dismissedIds'] as List?)?.map((e) => e.toString()).toSet() ??
        const <String>{};
    return NotificationsState(
      items: rawItems,
      dismissedIds: rawDismissed,
      ordersEnabled: (json['ordersEnabled'] as bool?) ?? true,
      promosEnabled: (json['promosEnabled'] as bool?) ?? true,
      wishlistEnabled: (json['wishlistEnabled'] as bool?) ?? true,
      securityEnabled: (json['securityEnabled'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.toJson()).toList(),
    'dismissedIds': dismissedIds.toList(),
    'ordersEnabled': ordersEnabled,
    'promosEnabled': promosEnabled,
    'wishlistEnabled': wishlistEnabled,
    'securityEnabled': securityEnabled,
  };
}

class NotificationsNotifier extends Notifier<NotificationsState> {
  static const _legacyKey = 'localbrand_notifications_v1';
  static const _prefix = 'localbrand_notifications_v1_';

  String _activeScope = 'guest';

  @override
  NotificationsState build() {
    ref.keepAlive();
    final user = ref.watch(authStateProvider);
    final scope = resolveUserScope(user);
    _activeScope = scope;
    _load(scope, user);
    return const NotificationsState();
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
    if (raw == null || raw.isEmpty) return;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      state = NotificationsState.fromJson(map);
    } catch (_) {}
  }

  Future<void> _persist() async {
    if (!ref.mounted) return;
    final scope = _activeScope;
    final payload = jsonEncode(state.toJson());
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    await ScopedPersistence.writeWithBackup(
      prefs: prefs,
      prefix: _prefix,
      primaryScope: scope,
      value: payload,
    );
  }

  /// បញ្ចូលការជូនដំណឹងពិតប្រាកដថ្មី (គោរព Preference និងមិនបង្កើតជាន់គ្នា)។
  Future<void> pushNotification(
    AppNotificationModel item, {
    bool dedupeById = true,
  }) async {
    if (!state.isCategoryEnabled(item.category)) return;
    if (dedupeById &&
        (state.dismissedIds.contains(item.id) ||
            state.items.any((e) => e.id == item.id))) {
      return;
    }

    final stamped = AppNotificationModel(
      id: item.id,
      category: item.category,
      period: NotificationPeriod.today,
      badgeKm: item.badgeKm,
      badgeEn: item.badgeEn,
      titleKm: item.titleKm,
      titleEn: item.titleEn,
      bodyKm: item.bodyKm,
      bodyEn: item.bodyEn,
      timeLabelKm: item.timeLabelKm,
      timeLabelEn: item.timeLabelEn,
      ctaLabelKm: item.ctaLabelKm,
      ctaLabelEn: item.ctaLabelEn,
      routeTarget: item.routeTarget,
      copyCode: item.copyCode,
      thumbnailUrl: item.thumbnailUrl,
      colorHex: item.colorHex,
      isRead: false,
      createdAtIso: item.createdAtIso ?? DateTime.now().toIso8601String(),
    );

    final withoutSameId = state.items.where((e) => e.id != item.id).toList();
    state = state.copyWith(items: [stamped, ...withoutSameId]);
    await _persist();
  }

  /// Sync ការជូនដំណឹងពីបញ្ជីការកុម្ម៉ង់ពិតពី Backend API។
  Future<void> syncFromOrders(List<OrderModel> orders) async {
    for (final order in orders.take(5)) {
      final shortCode = order.id.length > 6
          ? order.id.substring(order.id.length - 6).toUpperCase()
          : order.id.toUpperCase();
      final status = order.status;
      final notifId = 'real_order_${order.id}_$status';
      final isDelivered = status == 'Delivered';
      final isCancelled = status == 'Cancelled';
      final titleKm = isDelivered
          ? 'ការកុម្ម៉ង់ #$shortCode បានដឹកជញ្ជូនរួចរាល់'
          : isCancelled
          ? 'ការកុម្ម៉ង់ #$shortCode ត្រូវបានបោះបង់'
          : 'ការកុម្ម៉ង់ #$shortCode • $status';
      final titleEn = isDelivered
          ? 'Order #$shortCode Delivered'
          : isCancelled
          ? 'Order #$shortCode Cancelled'
          : 'Order #$shortCode • $status';

      await pushNotification(
        AppNotificationModel(
          id: notifId,
          category: NotificationCategory.orders,
          period: NotificationPeriod.today,
          badgeKm: status,
          badgeEn: status,
          titleKm: titleKm,
          titleEn: titleEn,
          bodyKm:
              'សរុប \$${order.totalUsd.toStringAsFixed(2)} • ${order.carrier} (${order.paymentMethod})',
          bodyEn:
              'Total \$${order.totalUsd.toStringAsFixed(2)} • ${order.carrier} (${order.paymentMethod})',
          timeLabelKm: 'ថ្មីៗនេះ',
          timeLabelEn: 'Just now',
          ctaLabelKm: 'តាមដានការកុម្ម៉ង់ →',
          ctaLabelEn: 'Track Order →',
          routeTarget: '/orders',
          colorHex: isDelivered
              ? 0xFF10B981
              : (isCancelled ? 0xFFEF4444 : 0xFF2563EB),
        ),
      );
    }
  }

  /// Sync ការជូនដំណឹងបញ្ចុះតម្លៃពិតសម្រាប់ទំនិញក្នុងបញ្ជីចង់បាន។
  Future<void> syncWishlistDrops(List<Product> wishlistedProducts) async {
    for (final product in wishlistedProducts) {
      final oldPrice = product.oldPrice;
      if (oldPrice == null || oldPrice <= product.price) continue;
      final pct = (((oldPrice - product.price) / oldPrice) * 100).round();
      final notifId = 'real_wishlist_drop_${product.id}';
      await pushNotification(
        AppNotificationModel(
          id: notifId,
          category: NotificationCategory.wishlist,
          period: NotificationPeriod.today,
          badgeKm: 'បញ្ចុះ -$pct%',
          badgeEn: '-$pct% Off',
          titleKm: '${product.nameKm} ចុះថ្លៃហើយ! 🔥',
          titleEn: '${product.name} Price Drop! 🔥',
          bodyKm:
              'តម្លៃថ្មី \$${product.price.toStringAsFixed(2)} (តម្លៃដើម \$${oldPrice.toStringAsFixed(2)})',
          bodyEn:
              'Now \$${product.price.toStringAsFixed(2)} (was \$${oldPrice.toStringAsFixed(2)})',
          timeLabelKm: 'ថ្មីៗនេះ',
          timeLabelEn: 'Just now',
          ctaLabelKm: 'មើលក្នុងបញ្ជីចង់បាន →',
          ctaLabelEn: 'View in Wishlist →',
          routeTarget: '/wishlist',
          thumbnailUrl: product.image,
          colorHex: 0xFFDB2777,
        ),
      );
    }
  }

  Future<void> markAsRead(String id) async {
    state = state.copyWith(
      items: [
        for (final item in state.items)
          if (item.id == id) item.copyWith(isRead: true) else item,
      ],
    );
    await _persist();
  }

  Future<void> markAllAsRead() async {
    state = state.copyWith(
      items: [for (final item in state.items) item.copyWith(isRead: true)],
    );
    await _persist();
  }

  Future<void> dismiss(String id) async {
    state = state.copyWith(
      items: state.items.where((e) => e.id != id).toList(),
      dismissedIds: {...state.dismissedIds, id},
    );
    await _persist();
  }

  Future<void> clearToday() async {
    final removedIds = state.items
        .where((e) => e.period == NotificationPeriod.today)
        .map((e) => e.id);
    state = state.copyWith(
      items: state.items
          .where((e) => e.period != NotificationPeriod.today)
          .toList(),
      dismissedIds: {...state.dismissedIds, ...removedIds},
    );
    await _persist();
  }

  Future<void> setPreferences({
    bool? ordersEnabled,
    bool? promosEnabled,
    bool? wishlistEnabled,
    bool? securityEnabled,
  }) async {
    state = state.copyWith(
      ordersEnabled: ordersEnabled,
      promosEnabled: promosEnabled,
      wishlistEnabled: wishlistEnabled,
      securityEnabled: securityEnabled,
    );
    await _persist();
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );
