import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/auth/auth_service.dart';
import 'package:localbrand/core/auth/session_events.dart';
import 'package:localbrand/core/router/app_router.dart';
import 'package:localbrand/features/auth/auth_screen.dart';
import 'package:localbrand/features/products/home_screen.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'appRouterProvider keeps single GoRouter instance and redirects on login/logout/401',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith(
            (ref) => Stream.value(const Catalog(products: [], source: 'test')),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (_, ref, _) {
              final router = ref.watch(appRouterProvider);
              return MaterialApp.router(routerConfig: router);
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final routerBefore = container.read(appRouterProvider);
      // Logged-out user redirects to /auth
      expect(find.byType(AuthScreen), findsOneWidget);

      // Login sets user -> same router refreshes and navigates to /
      container
          .read(authStateProvider.notifier)
          .setUser(
            const BackendUser(
              id: 'u1',
              name: 'Pa Panha',
              email: 'panha@example.com',
              role: 'customer',
            ),
          );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        identical(container.read(appRouterProvider), routerBefore),
        isTrue,
      );
      expect(find.byType(HomeScreen), findsOneWidget);

      // 401 SessionEvents -> clears authStateProvider -> redirects back to /auth
      SessionEvents.instance.notifyUnauthorized();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        identical(container.read(appRouterProvider), routerBefore),
        isTrue,
      );
      expect(find.byType(AuthScreen), findsOneWidget);
    },
  );
}
