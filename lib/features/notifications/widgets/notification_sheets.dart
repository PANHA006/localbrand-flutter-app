import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/notifications_controller.dart';
import '../data/notification_models.dart';

void showNotificationDetailSheet({
  required BuildContext context,
  required AppNotificationModel item,
  required bool isKm,
  required VoidCallback onPrimaryAction,
}) {
  final accent = Color(item.colorHex);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isKm ? item.badgeKm : item.badgeEn,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  isKm ? item.timeLabelKm : item.timeLabelEn,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isKm ? item.titleKm : item.titleEn,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              isKm ? item.bodyKm : item.bodyEn,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                onPrimaryAction();
              },
              child: Text(
                isKm ? item.ctaLabelKm : item.ctaLabelEn,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void showNotificationPreferencesSheet({
  required BuildContext context,
  required bool isKm,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Consumer(
      builder: (ctx, sheetRef, _) {
        final state = sheetRef.watch(notificationsProvider);
        final notifier = sheetRef.read(notificationsProvider.notifier);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    isKm ? 'ការកំណត់ការជូនដំណឹង' : 'Notification Preferences',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                SwitchListTile(
                  title: Text(
                    isKm ? 'ការកុម្ម៉ង់ & ដឹកជញ្ជូន' : 'Orders & Delivery',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  value: state.ordersEnabled,
                  onChanged: (v) => notifier.setPreferences(ordersEnabled: v),
                ),
                SwitchListTile(
                  title: Text(
                    isKm ? 'ប្រូម៉ូសិន & គូប៉ុង' : 'Promos & Vouchers',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  value: state.promosEnabled,
                  onChanged: (v) => notifier.setPreferences(promosEnabled: v),
                ),
                SwitchListTile(
                  title: Text(
                    isKm ? 'ការបញ្ចុះតម្លៃបញ្ជីចង់បាន' : 'Wishlist Price Drops',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  value: state.wishlistEnabled,
                  onChanged: (v) => notifier.setPreferences(wishlistEnabled: v),
                ),
                SwitchListTile(
                  title: Text(
                    isKm ? 'សុវត្ថិភាព & 2FA' : 'Security & 2FA Alerts',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  value: state.securityEnabled,
                  onChanged: (v) => notifier.setPreferences(securityEnabled: v),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
