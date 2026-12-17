import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/features/orders/order_repository.dart';
import 'package:localbrand/features/orders/track_order_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeOrderRepository extends OrderRepository {
  _FakeOrderRepository() : super(ApiClient());

  @override
  Future<Map<String, dynamic>> trackOrder(String orderNumber) async {
    return {
      'orderNumber': orderNumber,
      'status': 'Shipped',
      'shippingCarrier': 'VET Express',
      'selectedProvince': 'Phnom Penh',
      'paymentStatus': 'Paid',
      'total': 35.0,
      'itemsCount': 2,
      'paymentMethod': 'KHQR',
    };
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('TrackOrderScreen searches and displays tracked order details', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          orderRepositoryProvider.overrideWithValue(_FakeOrderRepository()),
        ],
        child: const MaterialApp(home: Scaffold(body: TrackOrderScreen())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'BC-884920');
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('BC-884920'), findsWidgets);
    expect(find.textContaining('VET Express'), findsOneWidget);
  });
}
