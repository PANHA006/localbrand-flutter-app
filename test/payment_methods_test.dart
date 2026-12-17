import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/features/settings/controllers/payment_methods_controller.dart';
import 'package:localbrand/features/settings/data/payment_method_models.dart';
import 'package:localbrand/features/settings/payment_methods_screen.dart';
import 'package:localbrand/features/settings/widgets/card_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CardNetwork & SavedCard', () {
    test('detects VISA, Mastercard, UnionPay from leading digits', () {
      expect(CardNetwork.detectFromDigits('4242'), CardNetwork.visa);
      expect(CardNetwork.detectFromDigits('5123'), CardNetwork.mastercard);
      expect(CardNetwork.detectFromDigits('6210'), CardNetwork.unionPay);
    });

    test('SavedCard.toJson never stores CVV or full 16-digit PAN', () {
      const card = SavedCard(
        id: '1',
        network: CardNetwork.visa,
        bankName: 'ABA Bank',
        last4: '4242',
        holderName: 'PA PANHA',
        expiry: '09/28',
      );
      final json = card.toJson();
      expect(json.containsKey('cvv'), isFalse);
      expect(json.containsKey('cardNumber'), isFalse);
      expect(json['last4'], '4242');
    });
  });

  group('PaymentMethodsNotifier', () {
    test(
      'saves, sets default, deletes cards and toggles linked accounts',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(paymentMethodsProvider.notifier);

        await notifier.saveCard(
          const SavedCard(
            id: 'c1',
            network: CardNetwork.visa,
            bankName: 'ABA Bank',
            last4: '4242',
            holderName: 'PA PANHA',
            expiry: '09/28',
          ),
        );
        await notifier.saveCard(
          const SavedCard(
            id: 'c2',
            network: CardNetwork.mastercard,
            bankName: 'ACLEDA Bank',
            last4: '8819',
            holderName: 'PA PANHA',
            expiry: '11/27',
          ),
        );

        var state = container.read(paymentMethodsProvider);
        expect(state.cards, hasLength(2));
        expect(state.defaultCard?.id, 'c1');

        await notifier.setDefaultCard('c2');
        state = container.read(paymentMethodsProvider);
        expect(state.defaultCard?.id, 'c2');

        await notifier.deleteCard('c2');
        state = container.read(paymentMethodsProvider);
        expect(state.cards, hasLength(1));
        expect(state.defaultCard?.id, 'c1');

        await notifier.toggleAbaLinked();
        await notifier.toggleAcledaLinked();
        state = container.read(paymentMethodsProvider);
        expect(state.abaLinked, isTrue);
        expect(state.acledaLinked, isTrue);
      },
    );
  });

  group('PaymentMethodsScreen & CardFormScreen', () {
    testWidgets(
      'renders PaymentMethodsScreen with KHQR, ABA, ACLEDA and PCI notice',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: PaymentMethodsScreen())),
        );
        await tester.pumpAndSettle();

        expect(find.text('វិធីទូទាត់ប្រាក់'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('PCI-DSS Level 1'),
          300,
        );
        expect(find.text('KHQR គ្រប់ធនាគារ'), findsOneWidget);
        expect(find.text('ABA Bank / ABA PAY'), findsOneWidget);
        expect(find.text('ACLEDA Mobile'), findsOneWidget);
        expect(find.textContaining('PCI-DSS Level 1'), findsOneWidget);
      },
    );

    testWidgets(
      'CardFormScreen updates live preview and auto-detects Mastercard',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: CardFormScreen())),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextField).first,
          '5123456789018819',
        );
        await tester.pump();

        expect(find.text('MASTERCARD'), findsOneWidget);
        expect(find.text('5123 4567 8901 8819'), findsNWidgets(2));
      },
    );
  });
}
