import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:localbrand/core/widgets/app_shell.dart';
import 'package:localbrand/core/widgets/sub_page_app_bar.dart';
import 'package:localbrand/features/notifications/controllers/notifications_controller.dart';
import 'package:localbrand/features/notifications/data/notification_models.dart';
import 'package:localbrand/features/notifications/notifications_screen.dart';
import 'package:localbrand/features/orders/controllers/orders_ui_controller.dart';
import 'package:localbrand/features/orders/order_repository.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/settings/controllers/vouchers_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'NotificationsScreen renders 72px header, filters, feed, and mark all read',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: NotificationsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(SubPageAppBar)).height, 72);
      expect(find.text('ការជូនដំណឹង'), findsOneWidget);
      expect(find.text('ទាំងអស់'), findsOneWidget);
      expect(find.text('មិនទាន់អាន (4)'), findsOneWidget);
      expect(find.text('ថ្ងៃនេះ (Today)'), findsOneWidget);
      expect(
        find.text('ការកុម្ម៉ង់ #BC-849201 កំពុងដឹកជញ្ជូន'),
        findsOneWidget,
      );

      await tester.tap(find.text('អានទាំងអស់'));
      await tester.pumpAndSettle();

      expect(container.read(notificationsProvider).unreadCount, 0);
      expect(find.text('មិនទាន់អាន (0)'), findsOneWidget);
    },
  );

  testWidgets(
    'Mobile Home header shows brand subtitle, bell badge, and opens /notifications',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          ShellRoute(
            builder: (_, state, child) =>
                AppShell(currentLocation: state.uri.path, child: child),
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const Center(child: Text('Home Body')),
              ),
            ],
          ),
          GoRoute(
            path: '/notifications',
            builder: (_, _) => const NotificationsScreen(),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Khmer Streetwear • ភ្នំពេញ'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsScreen), findsOneWidget);
    },
  );

  test('Real notifications sync from orders, wishlist drops, vouchers, and preferences', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifNotifier = container.read(notificationsProvider.notifier);

    // 1. Sync real orders
    await notifNotifier.syncFromOrders([
      OrderModel(
        id: '675f112233445566778899aa',
        customerName: 'Pa Panha',
        phone: '012345678',
        province: 'Phnom Penh',
        district: 'Chamkar Mon',
        address: 'St 271',
        status: 'Shipped',
        totalUsd: 42.50,
        paymentMethod: 'KHQR',
        carrier: 'VET Express',
        createdAt: DateTime(2026, 12, 16),
        items: const [],
      ),
    ]);

    expect(
      container
          .read(notificationsProvider)
          .items
          .any((n) => n.id == 'real_order_675f112233445566778899aa_Shipped'),
      isTrue,
    );

    // 2. Sync real wishlist price drops
    await notifNotifier.syncWishlistDrops([
      const Product(
        id: 77,
        name: 'Graphic Hoodie',
        nameKm: 'អាវហ៊ូឌី',
        category: 'Apparel',
        categoryKm: 'សម្លៀកបំពាក់',
        price: 18.0,
        oldPrice: 24.0,
        image: '',
        tag: 'Sale',
        tagKm: 'បញ្ចុះតម្លៃ',
        color: 'Black',
        colorKm: 'ខ្មៅ',
        stock: 5,
        description: '',
        descriptionKm: '',
      ),
    ]);

    expect(
      container
          .read(notificationsProvider)
          .items
          .any(
            (n) => n.id == 'real_wishlist_drop_77' && n.badgeEn == '-25% Off',
          ),
      isTrue,
    );

    // 3. Dismiss prevents duplicate re-sync
    await notifNotifier.dismiss('real_wishlist_drop_77');
    await notifNotifier.syncWishlistDrops([
      const Product(
        id: 77,
        name: 'Graphic Hoodie',
        nameKm: 'អាវហ៊ូឌី',
        category: 'Apparel',
        categoryKm: 'សម្លៀកបំពាក់',
        price: 18.0,
        oldPrice: 24.0,
        image: '',
        tag: 'Sale',
        tagKm: 'បញ្ចុះតម្លៃ',
        color: 'Black',
        colorKm: 'ខ្មៅ',
        stock: 5,
        description: '',
        descriptionKm: '',
      ),
    ]);
    expect(
      container
          .read(notificationsProvider)
          .items
          .any((n) => n.id == 'real_wishlist_drop_77'),
      isFalse,
    );

    // 4. Vouchers & Order rating emit real notifications
    final redeemed = await container
        .read(vouchersProvider.notifier)
        .redeemCode('LOCAL20');
    expect(redeemed, isTrue);
    expect(
      container
          .read(notificationsProvider)
          .items
          .any((n) => n.id == 'real_voucher_LOCAL20'),
      isTrue,
    );

    await container.read(ordersUiProvider.notifier).rateOrder('ORD-99', 5);
    expect(
      container
          .read(notificationsProvider)
          .items
          .any((n) => n.id == 'real_points_ORD-99'),
      isTrue,
    );

    // 5. Category preference blocks new notifications when disabled
    await notifNotifier.setPreferences(promosEnabled: false);
    await notifNotifier.pushNotification(
      const AppNotificationModel(
        id: 'blocked_promo',
        category: NotificationCategory.promos,
        period: NotificationPeriod.today,
        badgeKm: 'Promo',
        badgeEn: 'Promo',
        titleKm: 'Blocked',
        titleEn: 'Blocked',
        bodyKm: 'Blocked',
        bodyEn: 'Blocked',
        timeLabelKm: 'Now',
        timeLabelEn: 'Now',
        ctaLabelKm: 'View',
        ctaLabelEn: 'View',
        colorHex: 0xFF2563EB,
      ),
    );
    expect(
      container
          .read(notificationsProvider)
          .items
          .any((n) => n.id == 'blocked_promo'),
      isFalse,
    );
  });
}
