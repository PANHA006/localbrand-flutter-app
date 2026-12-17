import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/widgets/sub_page_app_bar.dart';
import 'package:localbrand/features/settings/controllers/security_controller.dart';
import 'package:localbrand/features/settings/data/security_models.dart';
import 'package:localbrand/features/settings/security_screen.dart';
import 'package:localbrand/features/settings/widgets/security_sheets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SecurityNotifier & Password Strength', () {
    test('calculates password strength across 4 levels', () {
      expect(calculatePasswordStrength(''), 0);
      expect(calculatePasswordStrength('abc'), 1);
      expect(calculatePasswordStrength('abcdef1'), 2);
      expect(calculatePasswordStrength('Abcdef12'), 3);
      expect(calculatePasswordStrength('Abcdef12!'), 4);
    });

    test('toggles 2FA, switches method, and signs out sessions', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(securityProvider.notifier);
      expect(container.read(securityProvider).securityScore, 95);

      await notifier.toggleTwoFactor(false);
      expect(container.read(securityProvider).twoFactorEnabled, isFalse);
      expect(container.read(securityProvider).securityScore, 70);

      await notifier.setTwoFactorMethod(TwoFactorMethod.authenticator);
      expect(
        container.read(securityProvider).twoFactorMethod,
        TwoFactorMethod.authenticator,
      );

      await notifier.signOutSession('sess-mac');
      expect(container.read(securityProvider).sessions, hasLength(2));

      await notifier.signOutAllOtherSessions();
      expect(container.read(securityProvider).sessions, hasLength(1));
      expect(container.read(securityProvider).sessions.first.isCurrent, isTrue);
    });
  });

  group('SecurityScreen', () {
    testWidgets(
      'renders 72px header, 2FA, password, sessions, and delete card',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: SecurityScreen())),
        );
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(SubPageAppBar)).height, 72);
        expect(find.text('ពាក្យសម្ងាត់ & សុវត្ថិភាព'), findsOneWidget);
        expect(find.textContaining('សុវត្ថិភាពគណនី'), findsOneWidget);
        expect(find.text('95%'), findsOneWidget);
        expect(find.text('SMS / Telegram OTP'), findsOneWidget);
        expect(find.text('Authenticator App'), findsOneWidget);
        expect(find.text('ផ្លាស់ប្ដូរពាក្យសម្ងាត់'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('ទំនាក់ទំនង និងការផ្ទៀងផ្ទាត់'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('ទំនាក់ទំនង និងការផ្ទៀងផ្ទាត់'), findsOneWidget);
        expect(find.text('អាសយដ្ឋានអ៊ីមែល'), findsOneWidget);
        expect(find.text('លេខទូរស័ព្ទ'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('iPhone 15 Pro Max'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('iPhone 15 Pro Max'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('លុបគណនីជាអចិន្ត្រៃយ៍'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('លុបគណនីជាអចិន្ត្រៃយ៍'), findsOneWidget);
      },
    );
  });
}
