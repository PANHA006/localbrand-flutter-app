import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import 'controllers/notifications_controller.dart';
import 'data/notification_models.dart';
import 'widgets/notification_card.dart';
import 'widgets/notification_sheets.dart';

enum _NotifFilter { all, unread, orders, promos, security }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  static const Color _royalBlue = Color(0xFF2563EB);
  _NotifFilter _filter = _NotifFilter.all;

  List<AppNotificationModel> _applyFilter(List<AppNotificationModel> items) {
    switch (_filter) {
      case _NotifFilter.all:
        return items;
      case _NotifFilter.unread:
        return items.where((e) => !e.isRead).toList();
      case _NotifFilter.orders:
        return items
            .where((e) => e.category == NotificationCategory.orders)
            .toList();
      case _NotifFilter.promos:
        return items
            .where(
              (e) =>
                  e.category == NotificationCategory.promos ||
                  e.category == NotificationCategory.wishlist,
            )
            .toList();
      case _NotifFilter.security:
        return items
            .where(
              (e) =>
                  e.category == NotificationCategory.security ||
                  e.category == NotificationCategory.rewards,
            )
            .toList();
    }
  }

  Future<void> _handleAction(AppNotificationModel item, bool isKm) async {
    await ref.read(notificationsProvider.notifier).markAsRead(item.id);
    if (!mounted) return;
    if (item.copyCode != null && item.copyCode!.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: item.copyCode!));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isKm
                ? 'បានចម្លងកូដ ${item.copyCode}!'
                : 'Copied code ${item.copyCode}!',
          ),
        ),
      );
      return;
    }
    if (item.routeTarget != null) {
      context.push(item.routeTarget!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final state = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);

    final filtered = _applyFilter(state.items);
    final todayItems = filtered
        .where((e) => e.period == NotificationPeriod.today)
        .toList();
    final earlierItems = filtered
        .where((e) => e.period == NotificationPeriod.earlier)
        .toList();

    return Scaffold(
      backgroundColor: pageBg,
      appBar: SubPageAppBar(
        title: isKm ? 'ការជូនដំណឹង' : 'Notifications',
        onBack: () => context.canPop() ? context.pop() : context.go('/'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                foregroundColor: _royalBlue,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: state.unreadCount == 0
                  ? null
                  : () => notifier.markAllAsRead(),
              child: Text(
                isKm ? 'អានទាំងអស់' : 'Mark all read',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () =>
                showNotificationPreferencesSheet(context: context, isKm: isKm),
            icon: const Icon(Icons.settings_outlined, size: 21),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter tabs
          Container(
            color: isDark ? const Color(0xFF0F1C38) : Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipPill(
                    label: isKm ? 'ទាំងអស់' : 'All',
                    selected: _filter == _NotifFilter.all,
                    onTap: () => setState(() => _filter = _NotifFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: isKm
                        ? 'មិនទាន់អាន (${state.unreadCount})'
                        : 'Unread (${state.unreadCount})',
                    selected: _filter == _NotifFilter.unread,
                    onTap: () => setState(() => _filter = _NotifFilter.unread),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: isKm
                        ? 'ការកុម្ម៉ង់ & ដឹកជញ្ជូន'
                        : 'Orders & Delivery',
                    selected: _filter == _NotifFilter.orders,
                    onTap: () => setState(() => _filter = _NotifFilter.orders),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: isKm ? 'ប្រូម៉ូសិន & គូប៉ុង' : 'Promos & Vouchers',
                    selected: _filter == _NotifFilter.promos,
                    onTap: () => setState(() => _filter = _NotifFilter.promos),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: isKm ? 'សុវត្ថិភាព & ពិន្ទុ' : 'Security & Points',
                    selected: _filter == _NotifFilter.security,
                    onTap: () =>
                        setState(() => _filter = _NotifFilter.security),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      isKm
                          ? 'មិនមានការជូនដំណឹងថ្មីទេ'
                          : 'No notifications to display',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    children: [
                      if (todayItems.isNotEmpty) ...[
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: _royalBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isKm ? 'ថ្ងៃនេះ (Today)' : 'Today',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => notifier.clearToday(),
                              child: Text(
                                isKm ? 'សម្អាតទាំងអស់' : 'Clear today',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        for (final item in todayItems) ...[
                          NotificationCard(
                            item: item,
                            isKm: isKm,
                            isDark: isDark,
                            onTap: () {
                              notifier.markAsRead(item.id);
                              showNotificationDetailSheet(
                                context: context,
                                item: item,
                                isKm: isKm,
                                onPrimaryAction: () =>
                                    _handleAction(item, isKm),
                              );
                            },
                            onActionTap: () => _handleAction(item, isKm),
                            onDismiss: () => notifier.dismiss(item.id),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                      if (earlierItems.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF94A3B8),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isKm ? 'ម្សិលមិញ & មុននេះ (Earlier)' : 'Earlier',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final item in earlierItems) ...[
                          NotificationCard(
                            item: item,
                            isKm: isKm,
                            isDark: isDark,
                            onTap: () {
                              notifier.markAsRead(item.id);
                              showNotificationDetailSheet(
                                context: context,
                                item: item,
                                isKm: isKm,
                                onPrimaryAction: () =>
                                    _handleAction(item, isKm),
                              );
                            },
                            onActionTap: () => _handleAction(item, isKm),
                            onDismiss: () => notifier.dismiss(item.id),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF2563EB)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155)),
          ),
        ),
      ),
    );
  }
}
