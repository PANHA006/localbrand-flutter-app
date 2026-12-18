import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/checkout/khqr_payment_screen.dart';
import '../../features/checkout/payment_models.dart';
import '../../features/checkout/payment_success_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/orders/order_detail_screen.dart';
import '../../features/orders/order_repository.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/orders/track_order_screen.dart';
import '../../features/products/home_screen.dart';
import '../../features/products/shop_screen.dart';
import '../../features/settings/addresses_screen.dart';
import '../../features/settings/edit_profile_screen.dart';
import '../../features/settings/payment_methods_screen.dart';
import '../../features/settings/security_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/vouchers_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/wishlist/wishlist_screen.dart';
import '../../core/auth/auth_service.dart';
import '../widgets/app_shell.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<BackendUser?>(authStateProvider, (_, _) => notifyListeners());
    ref.listen<int>(authRestoringProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isRestoring = ref.read(authStateProvider.notifier).isRestoring;
      if (isRestoring) return null;
      final isLoggedIn = ref.read(authStateProvider) != null;
      final goingToAuth = state.uri.path == '/auth';
      final goingToSplash = state.uri.path == '/splash';
      if (goingToSplash) return null;
      if (!isLoggedIn && !goingToAuth) {
        return '/auth';
      }
      if (isLoggedIn && goingToAuth) {
        return '/';
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const SizedBox(height: 12),
              Text('Page not found: ${state.uri.path}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    ),
    routes: _appRoutes,
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Kept for backward compatibility with existing widget tests.
final GoRouter appRouter = _buildRouter(isLoggedIn: true);

GoRouter _buildRouter({required bool isLoggedIn}) {
  return GoRouter(
    initialLocation: isLoggedIn ? '/' : '/auth',
    redirect: (context, state) {
      final goingToAuth = state.uri.path == '/auth';
      if (!isLoggedIn && !goingToAuth) {
        return '/auth';
      }
      if (isLoggedIn && goingToAuth) {
        return '/';
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56),
              const SizedBox(height: 12),
              Text('Page not found: ${state.uri.path}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    ),
    routes: _appRoutes,
  );
}

final List<RouteBase> _appRoutes = [
  // ពេញអេក្រង់ (គ្មាន bottom navigation) — Splash, Auth & Payment
  GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
  GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
  GoRoute(path: '/edit-profile', builder: (_, _) => const EditProfileScreen()),
  GoRoute(path: '/addresses', builder: (_, _) => const AddressesScreen()),
  GoRoute(
    path: '/payment-methods',
    builder: (_, _) => const PaymentMethodsScreen(),
  ),
  GoRoute(
    path: '/payment-success',
    builder: (context, state) {
      final args = state.extra;
      if (args is! PaymentSuccessArgs) {
        return const Scaffold(
          body: Center(child: Text('Missing receipt data')),
        );
      }
      return PaymentSuccessScreen(args: args);
    },
  ),
  GoRoute(
    path: '/payment',
    builder: (context, state) {
      final extraArgs = state.extra;
      final container = ProviderScope.containerOf(context, listen: false);
      final args = extraArgs is KhqrPaymentArgs
          ? extraArgs
          : container.read(activeKhqrPaymentProvider);
      if (args == null) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.qr_code_2_rounded, size: 52),
                  const SizedBox(height: 12),
                  const Text('Missing payment data'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/orders'),
                    child: const Text('View Orders'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return KhqrPaymentScreen(args: args);
    },
  ),
  GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
  GoRoute(
    path: '/settings/security',
    builder: (_, _) => const SecurityScreen(),
  ),
  GoRoute(
    path: '/settings/vouchers',
    builder: (_, _) => const VouchersScreen(),
  ),
  GoRoute(
    path: '/notifications',
    builder: (_, _) => const NotificationsScreen(),
  ),
  GoRoute(
    path: '/orders/detail',
    builder: (_, state) {
      final order = state.extra;
      if (order is OrderModel) {
        return OrderDetailScreen(order: order);
      }
      return const OrdersScreen();
    },
  ),
  ShellRoute(
    builder: (context, state, child) =>
        AppShell(currentLocation: state.uri.path, child: child),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/shop', builder: (_, _) => const ShopScreen()),
      GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
      GoRoute(path: '/wishlist', builder: (_, _) => const WishlistScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
      GoRoute(path: '/track', builder: (_, _) => const TrackOrderScreen()),
    ],
  ),
];
