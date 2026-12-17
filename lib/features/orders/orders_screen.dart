import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../notifications/controllers/notifications_controller.dart';
import '../products/product_model.dart';
import 'controllers/orders_ui_controller.dart';
import 'order_repository.dart';
import 'widgets/order_card.dart';
import 'widgets/order_rating_sheet.dart';
import 'widgets/orders_spotlight_card.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  static const Color _royalBlue = Color(0xFF2563EB);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isActiveStatus(String status) =>
      status == 'Processing' || status == 'Confirmed' || status == 'Shipped';

  List<OrderModel> _filterOrders(List<OrderModel> orders, OrdersUiState ui) {
    final q = ui.searchQuery.trim().toLowerCase();
    return orders.where((o) {
      final status = ui.effectiveStatus(o);
      final matchesTab = switch (ui.selectedTab) {
        OrderFilterTab.all => true,
        OrderFilterTab.active => _isActiveStatus(status),
        OrderFilterTab.delivered => status == 'Delivered',
        OrderFilterTab.cancelled => status == 'Cancelled',
      };
      if (!matchesTab) return false;
      if (q.isEmpty) return true;
      final inId = o.id.toLowerCase().contains(q);
      final inItems = o.items.any((i) => i.name.toLowerCase().contains(q));
      return inId || inItems;
    }).toList();
  }

  void _reorderItems(OrderModel order, bool isKm) {
    final cartNotifier = ref.read(cartProvider.notifier);

    if (order.items.isEmpty) {
      context.go('/shop');
      return;
    }

    for (var idx = 0; idx < order.items.length; idx++) {
      final item = order.items[idx];
      final product = Product(
        id: 900000 + order.id.hashCode.abs() % 90000 + idx,
        name: item.name,
        nameKm: item.name,
        category: 'Order',
        categoryKm: 'ទំនិញ',
        price: item.priceUsd,
        image: item.image,
        tag: '',
        tagKm: '',
        color: '',
        colorKm: '',
        stock: 99,
        description: '',
        descriptionKm: '',
      );
      cartNotifier.add(product, quantity: item.qty);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isKm
              ? 'បានបន្ថែមទំនិញពី #${order.id} ចូលកន្ត្រក'
              : 'Added items from #${order.id} to cart',
        ),
      ),
    );
    context.go('/cart');
  }

  Future<void> _openRating(OrderModel order, bool isKm) async {
    final ui = ref.read(ordersUiProvider);
    final stars = await showOrderRatingSheet(
      context,
      orderId: order.id,
      isKm: isKm,
      initialStars: ui.effectiveRating(order) ?? 5,
    );
    if (stars == null) return;
    final bonus = await ref
        .read(ordersUiProvider.notifier)
        .rateOrder(order.id, stars);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bonus > 0
              ? (isKm
                    ? 'អរគុណសម្រាប់ការវាយតម្លៃ $stars★! ទទួលបាន +$bonus BluePoints'
                    : 'Thanks for rating $stars★! Earned +$bonus BluePoints')
              : (isKm
                    ? 'បានធ្វើបច្ចុប្បន្នភាពការវាយតម្លៃ $stars★'
                    : 'Updated rating to $stars★'),
        ),
      ),
    );
  }

  void _openDetails(OrderModel order, bool isKm) {
    context.push('/orders/detail', extra: order);
  }

  Future<void> _confirmReceived(OrderModel order, bool isKm) async {
    await ref.read(ordersUiProvider.notifier).confirmReceived(order.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isKm
              ? 'បានបញ្ជាក់ការទទួលទំនិញ #${order.id} រួចរាល់'
              : 'Confirmed receipt for #${order.id}',
        ),
      ),
    );
  }

  Future<void> _cancelOrder(OrderModel order, bool isKm) async {
    await ref.read(ordersUiProvider.notifier).cancelOrder(order.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isKm ? 'បានបោះបង់ការកុម្ម៉ង់ #${order.id}' : 'Cancelled #${order.id}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final ui = ref.watch(ordersUiProvider);
    final uiNotifier = ref.read(ordersUiProvider.notifier);
    final ordersAsync = ref.watch(myOrdersProvider);
    ref.listen<AsyncValue<List<OrderModel>>>(myOrdersProvider, (_, next) {
      final orders = next.value;
      if (orders != null && orders.isNotEmpty) {
        Future.microtask(
          () => ref.read(notificationsProvider.notifier).syncFromOrders(orders),
        );
      }
    });

    return Container(
      color: _surfaceBg,
      child: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(height: 12),
                Text(
                  isKm
                      ? 'មិនអាចទាញទិន្នន័យកុម្ម៉ង់បានទេ'
                      : 'Unable to load orders',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _royalBlue),
                  onPressed: () => ref.invalidate(myOrdersProvider),
                  child: Text(isKm ? 'ព្យាយាមម្ដងទៀត' : 'Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (orders) {
          final allCount = orders.length;
          final activeCount = orders
              .where((o) => _isActiveStatus(ui.effectiveStatus(o)))
              .length;
          final deliveredCount = orders
              .where((o) => ui.effectiveStatus(o) == 'Delivered')
              .length;
          final cancelledCount = orders
              .where((o) => ui.effectiveStatus(o) == 'Cancelled')
              .length;

          final filtered = _filterOrders(orders, ui);
          final spotlightOrder =
              orders
                  .where((o) => ui.effectiveStatus(o) == 'Shipped')
                  .cast<OrderModel?>()
                  .firstWhere((_) => true, orElse: () => null) ??
              orders
                  .where((o) => _isActiveStatus(ui.effectiveStatus(o)))
                  .cast<OrderModel?>()
                  .firstWhere((_) => true, orElse: () => null);

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myOrdersProvider);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                // Search Bar
                TextField(
                  controller: _searchCtrl,
                  onChanged: uiNotifier.setSearchQuery,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: ui.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              uiNotifier.setSearchQuery('');
                            },
                          )
                        : null,
                    hintText: isKm
                        ? 'ស្វែងរកតាមលេខកុម្ម៉ង់ ឬ ឈ្មោះទំនិញ...'
                        : 'Search by order ID or product...',
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Status Filter Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: isKm ? 'ទាំងអស់' : 'All',
                        count: allCount,
                        selected: ui.selectedTab == OrderFilterTab.all,
                        onTap: () => uiNotifier.setTab(OrderFilterTab.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: isKm ? 'កំពុងដឹកជញ្ជូន' : 'Active',
                        count: activeCount,
                        selected: ui.selectedTab == OrderFilterTab.active,
                        onTap: () => uiNotifier.setTab(OrderFilterTab.active),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: isKm ? 'បានទទួល' : 'Delivered',
                        count: deliveredCount,
                        selected: ui.selectedTab == OrderFilterTab.delivered,
                        onTap: () =>
                            uiNotifier.setTab(OrderFilterTab.delivered),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: isKm ? 'បានបោះបង់' : 'Cancelled',
                        count: cancelledCount,
                        selected: ui.selectedTab == OrderFilterTab.cancelled,
                        onTap: () =>
                            uiNotifier.setTab(OrderFilterTab.cancelled),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Live Delivery Spotlight Banner
                if (spotlightOrder != null &&
                    (ui.selectedTab == OrderFilterTab.all ||
                        ui.selectedTab == OrderFilterTab.active) &&
                    ui.searchQuery.trim().isEmpty) ...[
                  OrdersSpotlightCard(
                    order: spotlightOrder,
                    effectiveStatus: ui.effectiveStatus(spotlightOrder),
                    isKm: isKm,
                    onTrackTap: () => _openDetails(spotlightOrder, isKm),
                  ),
                  const SizedBox(height: 14),
                ],

                if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 42,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 46,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isKm ? 'មិនមានការកុម្ម៉ង់ទេ' : 'No orders found',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final order in filtered) ...[
                    RedesignedOrderCard(
                      order: order,
                      effectiveStatus: ui.effectiveStatus(order),
                      effectiveRating: ui.effectiveRating(order),
                      isKm: isKm,
                      onTap: () => _openDetails(order, isKm),
                      onTrackTap: () => _openDetails(order, isKm),
                      onConfirmReceivedTap: () => _confirmReceived(order, isKm),
                      onCancelTap: () => _cancelOrder(order, isKm),
                      onReorderTap: () => _reorderItems(order, isKm),
                      onRateTap: () => _openRating(order, isKm),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF334155),
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.22)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF475569),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
