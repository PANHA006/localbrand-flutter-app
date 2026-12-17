import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/api/api_exception.dart';
import 'package:localbrand/core/auth/auth_service.dart';
import 'package:localbrand/core/auth/token_storage.dart';
import 'package:localbrand/features/auth/auth_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  bool shouldFail = false;

  _FakeAuthService()
    : super(apiClient: ApiClient(), tokenStorage: TokenStorage());

  @override
  Future<BackendUser> signIn(String email, String password) async {
    if (shouldFail) {
      throw const ApiException('Invalid credentials', statusCode: 401);
    }
    return BackendUser(
      id: 'user-1',
      name: 'Pa Panha',
      email: email,
      role: 'customer',
    );
  }

  @override
  Future<BackendUser?> signInWithGoogle() async {
    return const BackendUser(
      id: 'google-1',
      name: 'Panha Google',
      email: 'panha.google@gmail.com',
      role: 'customer',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'AuthScreen validates, handles login error, and navigates on success',
    (tester) async {
      final fakeAuth = _FakeAuthService()..shouldFail = true;
      final container = ProviderContainer(
        overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/auth',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('Home Target')),
          ),
          GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);

      // Enter invalid credentials -> SnackBar error
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'panha@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Secret123!');
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();

      expect(find.text('Invalid credentials'), findsOneWidget);
      expect(container.read(authStateProvider), isNull);

      // Succeed login -> sets authStateProvider & navigates home
      fakeAuth.shouldFail = false;
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();

      expect(container.read(authStateProvider)?.email, 'panha@example.com');
      expect(find.text('Home Target'), findsOneWidget);
    },
  );

  testWidgets('AuthScreen Google button signs in and navigates home', (
    tester,
  ) async {
    final fakeAuth = _FakeAuthService();
    final container = ProviderContainer(
      overrides: [authServiceProvider.overrideWithValue(fakeAuth)],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/auth',
      routes: [
        GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('Home Target')),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue with Google'));
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Meta'), findsNothing);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(container.read(authStateProvider)?.email, 'panha.google@gmail.com');
    expect(find.text('Home Target'), findsOneWidget);
  });
}
