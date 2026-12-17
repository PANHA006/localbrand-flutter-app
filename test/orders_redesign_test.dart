import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:localbrand/core/widgets/sub_page_app_bar.dart';
import 'package:localbrand/features/orders/controllers/orders_ui_controller.dart';
import 'package:localbrand/features/orders/order_detail_screen.dart';
import 'package:localbrand/features/orders/order_repository.dart';
import 'package:localbrand/features/orders/orders_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final sampleOrders = [
    OrderModel(
      id: 'BC-849201',
      customerName: 'Pa Panha',
      phone: '0969859006',
      province: 'Phnom Penh',
      district: 'Chamkar Mon',
      address: 'K13, Toul Tom Poung',
      carrier: 'VET',
      paymentMethod: 'KHQR',
      paymentStatus: 'Paid',
      totalUsd: 188.0,
      itemsCount: 2,
      status: 'Shipped',
      createdAt: DateTime(2026, 12, 15, 14, 5),
      items: const [
        OrderItemModel(
          name: 'AeroPods Pro Wireless',
          image: '',
          qty: 1,
          priceUsd: 129.0,
        ),
        OrderItemModel(
          name: 'Urban Commuter Pack 22L',
          image: '',
          qty: 1,
          priceUsd: 59.0,
        ),
      ],
    ),
    OrderModel(
      id: 'BC-847910',
      customerName: 'Pa Panha',
      phone: '0969859006',
      province: 'Phnom Penh',
      district: 'Chamkar Mon',
      address: 'K13, Toul Tom Poung',
      carrier: 'VET',
      paymentMethod: 'ABA',
      paymentStatus: 'Paid',
      totalUsd: 174.0,
      itemsCount: 1,
      status: 'Delivered',
      createdAt: DateTime(2026, 11, 28),
      items: const [
        OrderItemModel(
          name: 'Studio Over-Ear ANC',
          image: '',
          qty: 1,
          priceUsd: 174.0,
        ),
      ],
    ),
  ];

  test(
    'OrdersUiNotifier handles confirmReceived, cancelOrder, and rateOrder',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(ordersUiProvider.notifier);
      await notifier.confirmReceived('BC-849201');
      expect(
        container.read(ordersUiProvider).effectiveStatus(sampleOrders.first),
        'Delivered',
      );

      final earned = await notifier.rateOrder('BC-849201', 5);
      expect(earned, 50);
      expect(container.read(ordersUiProvider).bluePointsBonus, 50);

      await notifier.cancelOrder('BC-999');
      expect(
        container.read(ordersUiProvider).cancelledOrderIds.contains('BC-999'),
        isTrue,
      );
    },
  );

  testWidgets('OrdersScreen navigates to OrderDetailScreen on Track tap', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/orders',
      routes: [
        GoRoute(
          path: '/orders',
          builder: (_, _) => const Scaffold(body: OrdersScreen()),
        ),
        GoRoute(
          path: '/orders/detail',
          builder: (_, state) =>
              OrderDetailScreen(order: state.extra as OrderModel),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myOrdersProvider.overrideWith((ref) => Stream.value(sampleOrders)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ទាំងអស់'), findsOneWidget);
    expect(find.text('កំពុងដឹកជញ្ជូន'), findsNWidgets(2));
    expect(find.text('តាមដានផ្ទាល់'), findsOneWidget);
    expect(find.text('AeroPods Pro Wireless'), findsOneWidget);
    expect(find.text('វាយតម្លៃ'), findsOneWidget);
    expect(find.text('បោះបង់'), findsNothing);

    // Tap តាមដានទំនិញ to navigate to dedicated OrderDetailScreen
    await tester.tap(find.text('តាមដានទំនិញ'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailScreen), findsOneWidget);
    expect(tester.getSize(find.byType(SubPageAppBar)).height, 72);
    expect(find.text('ព័ត៌មានលម្អិតការកុម្ម៉ង់'), findsOneWidget);
    expect(find.text('ដំណើរការដឹកជញ្ជូន (TRACKING)'), findsOneWidget);
    expect(find.textContaining('VET-849201KH'), findsOneWidget);

    // Confirm received from sticky bottom bar
    await tester.tap(find.text('បញ្ជាក់ថាបានទទួលទំនិញ ✓'));
    await tester.pumpAndSettle();

    expect(find.text('វាយតម្លៃផ្កាយ ★'), findsOneWidget);
  });
}
