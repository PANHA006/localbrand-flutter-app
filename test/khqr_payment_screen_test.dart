import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/config/app_config.dart';
import 'package:localbrand/features/checkout/checkout_service.dart';
import 'package:localbrand/features/checkout/khqr_payment_screen.dart';
import 'package:localbrand/features/checkout/payment_models.dart';
import 'package:localbrand/features/checkout/widgets/khqr_ticket_card.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCheckoutService extends CheckoutService {
  int checks = 0;

  _FakeCheckoutService() : super(ApiClient());

  @override
  Future<PaymentCheckResult> checkPayment(String orderNumber) async {
    checks++;
    if (checks >= 2) {
      return PaymentCheckResult(
        state: PaymentCheckState.paid,
        orderNumber: orderNumber,
        message: 'Paid successfully',
      );
    }
    return PaymentCheckResult(
      state: PaymentCheckState.pending,
      orderNumber: orderNumber,
      message: 'Waiting for payment',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // 1x1 transparent PNG Data URI
  const sampleQrDataUri =
      'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

  testWidgets('KhqrPaymentScreen displays QR, amount, and updates on poll', (
    tester,
  ) async {
    final fakeService = _FakeCheckoutService();
    final args = KhqrPaymentArgs(
      orderNumber: 'BC-990011',
      total: 25.0,
      totalKhr: 102500,
      khqr: KhqrPayload(
        orderNumber: 'BC-990011',
        paid: false,
        configured: true,
        autoVerifyEnabled: true,
        qrString: '000201010212',
        qrDataUrl: sampleQrDataUri,
        md5: 'abc123',
        currency: 'USD',
        amount: 25.0,
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          checkoutServiceProvider.overrideWithValue(fakeService),
          catalogProvider.overrideWith(
            (ref) => Stream.value(const Catalog(products: [], source: 'test')),
          ),
        ],
        child: MaterialApp(home: KhqrPaymentScreen(args: args)),
      ),
    );
    await tester.pump();

    expect(find.byType(KhqrTicketCard), findsOneWidget);
    expect(find.textContaining('Member of Bakong'), findsOneWidget);
    expect(find.text('ABA'), findsOneWidget);
    expect(find.textContaining('BC-990011'), findsWidgets);
    expect(find.textContaining('25.00'), findsWidgets);
    expect(find.byType(Image), findsOneWidget);

    // Advance past khqrPollInterval to trigger first poll (pending) and second poll (paid)
    await tester.pump(AppConfig.khqrPollInterval);
    await tester.pump(AppConfig.khqrPollInterval);
    await tester.pumpAndSettle();

    expect(fakeService.checks, greaterThanOrEqualTo(2));
    expect(find.textContaining('បង់ប្រាក់ជោគជ័យ!'), findsOneWidget);
  });
}
