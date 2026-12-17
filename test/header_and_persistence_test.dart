import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/auth/auth_service.dart';
import 'package:localbrand/core/widgets/sub_page_app_bar.dart';
import 'package:localbrand/features/settings/addresses_screen.dart';
import 'package:localbrand/features/settings/controllers/addresses_controller.dart';
import 'package:localbrand/features/settings/controllers/payment_methods_controller.dart';
import 'package:localbrand/features/settings/data/payment_method_models.dart';
import 'package:localbrand/features/settings/data/stored_address.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'SubPageAppBar has 72px height and AddressesScreen has no subtitle',
    (tester) async {
      const appBar = SubPageAppBar(title: 'Test');
      expect(appBar.preferredSize.height, 72);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: AddressesScreen())),
      );
      await tester.pumpAndSettle();

      expect(find.text('អាសយដ្ឋានដឹកជញ្ជូន'), findsOneWidget);
      expect(find.textContaining('អាសយដ្ឋានបានរក្សាទុក'), findsNothing);
      expect(tester.getSize(find.byType(SubPageAppBar)).height, 72);
    },
  );

  test(
    'Addresses and PaymentMethods persist across logout, re-login, and refresh',
    () async {
      const user = BackendUser(
        id: 'user-123',
        email: 'panha@example.com',
        name: 'Pa Panha',
        role: 'customer',
      );

      final container1 = ProviderContainer();
      addTearDown(container1.dispose);

      container1.read(authStateProvider.notifier).setUser(user);

      final addrNotifier = container1.read(addressesProvider.notifier);
      await addrNotifier.saveAddress(
        const StoredAddress(
          id: 'addr-1',
          label: 'ផ្ទះ',
          recipientName: 'Pa Panha',
          phone: '012345678',
          province: 'ភ្នំពេញ',
          district: 'ចំការមន',
          commune: 'ទួលទំពូងទី១',
          village: 'ភូមិ១',
          streetAddress: 'St 271',
          carrier: 'VET Express',
          isDefault: true,
        ),
      );

      final payNotifier = container1.read(paymentMethodsProvider.notifier);
      await payNotifier.saveCard(
        const SavedCard(
          id: 'card-1',
          network: CardNetwork.visa,
          bankName: 'ABA Bank',
          last4: '4242',
          holderName: 'PA PANHA',
          expiry: '09/28',
        ),
      );

      expect(container1.read(addressesProvider), hasLength(1));
      expect(container1.read(paymentMethodsProvider).cards, hasLength(1));

      // Simulate logout -> login again
      container1.read(authStateProvider.notifier).setUser(null);
      container1.read(addressesProvider);
      container1.read(paymentMethodsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      container1.read(authStateProvider.notifier).setUser(user);
      container1.read(addressesProvider);
      container1.read(paymentMethodsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(container1.read(addressesProvider), hasLength(1));
      expect(container1.read(addressesProvider).first.id, 'addr-1');
      expect(container1.read(paymentMethodsProvider).cards, hasLength(1));
      expect(container1.read(paymentMethodsProvider).cards.first.id, 'card-1');

      // Simulate app refresh (new ProviderContainer) with different id, same email
      const userReLoggedIn = BackendUser(
        id: '',
        email: 'PANHA@example.com',
        name: 'Pa Panha',
        role: 'customer',
      );
      final container2 = ProviderContainer();
      addTearDown(container2.dispose);
      container2.read(authStateProvider.notifier).setUser(userReLoggedIn);
      container2.read(addressesProvider);
      container2.read(paymentMethodsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(container2.read(addressesProvider), hasLength(1));
      expect(container2.read(paymentMethodsProvider).cards, hasLength(1));
    },
  );
}
