import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/auth/auth_service.dart';
import 'package:localbrand/core/widgets/sub_page_app_bar.dart';
import 'package:localbrand/features/settings/controllers/vouchers_controller.dart';
import 'package:localbrand/features/settings/vouchers_screen.dart';
import 'package:localbrand/features/settings/widgets/voucher_ticket_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('VouchersNotifier seeds welcome vouchers for new users, redeems & claims VIP', () async {
    const newUser = BackendUser(
      id: 'u-new',
      email: 'newmember@example.com',
      name: 'New Member',
      role: 'customer',
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(authStateProvider.notifier).setUser(newUser);
    final notifier = container.read(vouchersProvider.notifier);

    final initial = container.read(vouchersProvider);
    expect(initial, hasLength(7));
    expect(initial.firstWhere((v) => v.code == 'TEST010').isUsable, isTrue);
    expect(initial.firstWhere((v) => v.code == 'NEWUSER5').isUsable, isTrue);

    final redeemed = await notifier.redeemCode('LOCAL20');
    expect(redeemed, isTrue);
    expect(container.read(vouchersProvider), hasLength(8));

    final claimed = await notifier.claimBluePlusVip();
    expect(claimed, isTrue);
    expect(container.read(vouchersProvider), hasLength(9));
    expect(
      container.read(vouchersProvider).any((v) => v.code == 'BLUEVIP8'),
      isTrue,
    );
  });

  testWidgets(
    'VouchersScreen renders 72px header, redeem, VIP banner, and tickets',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: VouchersScreen())),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(SubPageAppBar)).height, 72);
      expect(find.text('គូប៉ុងបញ្ចុះតម្លៃ'), findsOneWidget);
      expect(find.text('Blue+ VIP Gift'), findsOneWidget);
      expect(find.byType(VoucherTicketCard), findsWidgets);
      expect(find.text('WELCOME10'), findsOneWidget);

      // Redeem LOCAL20
      await tester.enterText(find.byType(TextField), 'LOCAL20');
      await tester.tap(find.text('រក្សាទុក'));
      await tester.pumpAndSettle();
      expect(find.text('LOCAL20'), findsWidgets);

      // Claim Blue+ VIP Gift
      await tester.ensureVisible(find.text('ទទួលយក'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ទទួលយក'));
      await tester.pumpAndSettle();
      expect(find.text('បានទទួល'), findsOneWidget);
    },
  );
}
