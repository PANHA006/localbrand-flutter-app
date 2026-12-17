import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../notifications/data/notification_models.dart';
import '../order_repository.dart';

enum OrderFilterTab { all, active, delivered, cancelled }

class OrdersUiState {
  final OrderFilterTab selectedTab;
  final String searchQuery;
  final bool isSearchOpen;
  final Set<String> confirmedOrderIds;
  final Set<String> cancelledOrderIds;
  final Map<String, int> ratingsByOrderId;
  final int bluePointsBonus;

  const OrdersUiState({
    this.selectedTab = OrderFilterTab.all,
    this.searchQuery = '',
    this.isSearchOpen = false,
    this.confirmedOrderIds = const {},
    this.cancelledOrderIds = const {},
    this.ratingsByOrderId = const {},
    this.bluePointsBonus = 0,
  });

  OrdersUiState copyWith({
    OrderFilterTab? selectedTab,
    String? searchQuery,
    bool? isSearchOpen,
    Set<String>? confirmedOrderIds,
    Set<String>? cancelledOrderIds,
    Map<String, int>? ratingsByOrderId,
    int? bluePointsBonus,
  }) {
    return OrdersUiState(
      selectedTab: selectedTab ?? this.selectedTab,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearchOpen: isSearchOpen ?? this.isSearchOpen,
      confirmedOrderIds: confirmedOrderIds ?? this.confirmedOrderIds,
      cancelledOrderIds: cancelledOrderIds ?? this.cancelledOrderIds,
      ratingsByOrderId: ratingsByOrderId ?? this.ratingsByOrderId,
      bluePointsBonus: bluePointsBonus ?? this.bluePointsBonus,
    );
  }

  String effectiveStatus(OrderModel order) {
    if (cancelledOrderIds.contains(order.id)) return 'Cancelled';
    if (confirmedOrderIds.contains(order.id)) return 'Delivered';
    return order.status;
  }

  int? effectiveRating(OrderModel order) {
    return ratingsByOrderId[order.id] ?? order.rating;
  }
}

final ordersUiProvider = NotifierProvider<OrdersUiNotifier, OrdersUiState>(
  OrdersUiNotifier.new,
);

class OrdersUiNotifier extends Notifier<OrdersUiState> {
  static const _prefsKeyPrefix = 'orders_ui_v1_';

  String _activeScope = 'guest';
  Future<void>? _pendingLoad;

  String _keyForScope(String scope) => '$_prefsKeyPrefix$scope';

  @override
  OrdersUiState build() {
    final user = ref.watch(authStateProvider);
    final scope = (user != null && user.id.isNotEmpty) ? user.id : 'guest';
    _activeScope = scope;
    _pendingLoad = _load(scope);
    return const OrdersUiState();
  }

  Future<void> _load(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    if (_activeScope != scope) return;

    final raw = prefs.getString(_keyForScope(scope));
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || _activeScope != scope) return;
      final confirmed = ((decoded['confirmedOrderIds'] as List?) ?? const [])
          .map((e) => e.toString())
          .toSet();
      final cancelled = ((decoded['cancelledOrderIds'] as List?) ?? const [])
          .map((e) => e.toString())
          .toSet();
      final rawRatings = (decoded['ratingsByOrderId'] as Map?) ?? const {};
      final ratings = <String, int>{};
      for (final entry in rawRatings.entries) {
        final v = int.tryParse(entry.value.toString());
        if (v != null) ratings[entry.key.toString()] = v;
      }
      final bonus = (decoded['bluePointsBonus'] as num?)?.toInt() ?? 0;

      state = state.copyWith(
        confirmedOrderIds: confirmed,
        cancelledOrderIds: cancelled,
        ratingsByOrderId: ratings,
        bluePointsBonus: bonus,
      );
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyForScope(_activeScope),
      jsonEncode({
        'confirmedOrderIds': state.confirmedOrderIds.toList(),
        'cancelledOrderIds': state.cancelledOrderIds.toList(),
        'ratingsByOrderId': state.ratingsByOrderId,
        'bluePointsBonus': state.bluePointsBonus,
      }),
    );
  }

  void setTab(OrderFilterTab tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleSearch() {
    final nextOpen = !state.isSearchOpen;
    state = state.copyWith(
      isSearchOpen: nextOpen,
      searchQuery: nextOpen ? state.searchQuery : '',
    );
  }

  Future<void> confirmReceived(String orderId) async {
    await _pendingLoad;
    final nextConfirmed = {...state.confirmedOrderIds, orderId};
    final nextCancelled = {...state.cancelledOrderIds}..remove(orderId);
    state = state.copyWith(
      confirmedOrderIds: nextConfirmed,
      cancelledOrderIds: nextCancelled,
    );
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_order_delivered_$orderId',
              category: NotificationCategory.orders,
              period: NotificationPeriod.today,
              badgeKm: 'បានទទួល',
              badgeEn: 'Delivered',
              titleKm: 'បានទទួលទំនិញ #$orderId រួចរាល់!',
              titleEn: 'Order #$orderId Confirmed Received!',
              bodyKm: 'អរគុណសម្រាប់ការបញ្ជាទិញជាមួយ localbrand.។',
              bodyEn: 'Thank you for shopping with localbrand.',
              timeLabelKm: 'ទើបតែធ្វើបច្ចុប្បន្នភាព',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'មើលការកុម្ម៉ង់ →',
              ctaLabelEn: 'View Order →',
              routeTarget: '/orders',
              colorHex: 0xFF10B981,
            ),
          );
    }
  }

  Future<void> cancelOrder(String orderId) async {
    await _pendingLoad;
    final nextCancelled = {...state.cancelledOrderIds, orderId};
    state = state.copyWith(cancelledOrderIds: nextCancelled);
    await _persist();
    if (ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_order_cancelled_$orderId',
              category: NotificationCategory.orders,
              period: NotificationPeriod.today,
              badgeKm: 'បានបោះបង់',
              badgeEn: 'Cancelled',
              titleKm: 'ការកុម្ម៉ង់ #$orderId ត្រូវបានបោះបង់',
              titleEn: 'Order #$orderId Cancelled',
              bodyKm: 'ការកុម្ម៉ង់របស់អ្នកត្រូវបានបោះបង់ដោយជោគជ័យ។',
              bodyEn: 'Your order has been cancelled.',
              timeLabelKm: 'ទើបតែធ្វើបច្ចុប្បន្នភាព',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'មើលប្រវត្តិកុម្ម៉ង់ →',
              ctaLabelEn: 'View Orders →',
              routeTarget: '/orders',
              colorHex: 0xFFEF4444,
            ),
          );
    }
  }

  Future<int> rateOrder(String orderId, int stars) async {
    await _pendingLoad;
    final alreadyRated = state.ratingsByOrderId.containsKey(orderId);
    final nextRatings = {...state.ratingsByOrderId, orderId: stars.clamp(1, 5)};
    final bonusEarned = alreadyRated ? 0 : 50;
    state = state.copyWith(
      ratingsByOrderId: nextRatings,
      bluePointsBonus: state.bluePointsBonus + bonusEarned,
    );
    await _persist();
    if (bonusEarned > 0 && ref.mounted) {
      await ref
          .read(notificationsProvider.notifier)
          .pushNotification(
            AppNotificationModel(
              id: 'real_points_$orderId',
              category: NotificationCategory.rewards,
              period: NotificationPeriod.today,
              badgeKm: 'BluePoints',
              badgeEn: 'BluePoints',
              titleKm: 'អ្នកទទួលបាន +$bonusEarned BluePoints ★',
              titleEn: 'You Earned +$bonusEarned BluePoints ★',
              bodyKm:
                  'អរគុណសម្រាប់ការវាយតម្លៃផ្កាយ $stars លើការកុម្ម៉ង់ #$orderId។',
              bodyEn: 'Thanks for rating $stars stars on order #$orderId.',
              timeLabelKm: 'ទើបតែទទួលបាន',
              timeLabelEn: 'Just now',
              ctaLabelKm: 'មើលគូប៉ុងរបស់ខ្ញុំ →',
              ctaLabelEn: 'View My Vouchers →',
              routeTarget: '/settings/vouchers',
              colorHex: 0xFF7C3AED,
            ),
          );
    }
    return bonusEarned;
  }
}
