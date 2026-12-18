import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/controllers/notifications_controller.dart';
import '../auth/auth_service.dart';
import '../l10n/app_strings.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import 'home_header_widgets.dart';

class AppShell extends ConsumerWidget {
  final Widget child;
  final String currentLocation;

  const AppShell({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  int _selectedIndex() {
    if (currentLocation.startsWith('/shop')) return 1;
    if (currentLocation.startsWith('/cart') ||
        currentLocation.startsWith('/checkout')) {
      return 2;
    }
    if (currentLocation.startsWith('/wishlist')) return 3;
    if (currentLocation.startsWith('/settings') ||
        currentLocation.startsWith('/auth') ||
        currentLocation.startsWith('/orders')) {
      return 4;
    }
    return 0;
  }

  String? _pageTitle(AppStrings strings, int cartCount, int wishlistCount) {
    if (currentLocation.startsWith('/shop')) return strings.shop;
    if (currentLocation.startsWith('/cart')) {
      return cartCount > 0 ? '${strings.cart} ($cartCount)' : strings.cart;
    }
    if (currentLocation.startsWith('/wishlist')) {
      return wishlistCount > 0
          ? '${strings.wishlist} ($wishlistCount)'
          : strings.wishlist;
    }
    if (currentLocation.startsWith('/settings')) return strings.settings;
    if (currentLocation.startsWith('/checkout')) return strings.checkoutTitle;
    if (currentLocation.startsWith('/auth')) {
      return strings.isKm ? 'គណនីអតិថិជន' : 'Customer Login';
    }
    if (currentLocation.startsWith('/orders')) {
      return strings.isKm ? 'ប្រវត្តិកុម្ម៉ង់' : 'Orders';
    }
    if (currentLocation.startsWith('/track')) {
      return strings.isKm ? 'តាមដានការកុម្ម៉ង់' : 'Track Order';
    }
    return null;
  }

  bool _isActiveRoute(String route) {
    if (route == '/') return currentLocation == '/';
    return currentLocation.startsWith(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    final themeMode = ref.watch(themeModeProvider);
    final cartCount = ref.watch(cartProvider).totalCount;
    final wishlistCount = ref.watch(wishlistProvider).length;
    final strings = AppStrings(lang);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isWide = MediaQuery.sizeOf(context).width >= 960;
    final pageTitle = _pageTitle(strings, cartCount, wishlistCount);
    final isSubPage =
        currentLocation.startsWith('/checkout') ||
        currentLocation.startsWith('/auth') ||
        currentLocation.startsWith('/orders');
    final showBack = !isWide && (pageTitle != null);

    final headerBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final iconColor = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF334155);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(isWide ? 104 : 72),
        child: Container(
          decoration: BoxDecoration(
            color: headerBg,
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
          child: Column(
            children: [
              if (isWide)
                Container(
                  width: double.infinity,
                  color: AppTheme.announcementBg,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 16,
                  ),
                  child: Text(
                    strings.announcement,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              Expanded(
                child: AppBar(
                  toolbarHeight: 72,
                  backgroundColor: Colors.transparent,
                  foregroundColor: titleColor,
                  centerTitle: !isWide && pageTitle != null,
                  leading: showBack
                      ? IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else if (isSubPage) {
                              context.go(
                                currentLocation.startsWith('/checkout')
                                    ? '/cart'
                                    : '/settings',
                              );
                            } else {
                              context.go('/');
                            }
                          },
                          icon: Icon(
                            Icons.chevron_left,
                            size: 26,
                            color: iconColor,
                          ),
                        )
                      : null,
                  title: (pageTitle == null && !isWide)
                      ? HomeBrandHeaderTitle(
                          isDark: isDark,
                          titleColor: titleColor,
                          onTap: () => context.go('/'),
                        )
                      : (pageTitle == null || isWide)
                      ? InkWell(
                          onTap: () => context.go('/'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'localbrand',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: theme.colorScheme.primary,
                                              letterSpacing: -0.4,
                                            ),
                                      ),
                                      TextSpan(
                                        text: '.',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: theme.colorScheme.primary,
                                            ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        )
                      : currentLocation.startsWith('/cart')
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              lang == 'km' ? 'កន្ត្រក' : 'Cart',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: titleColor,
                              ),
                            ),
                            if (cartCount > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '$cartCount',
                                  style: const TextStyle(
                                    color: Color(0xFF2563EB),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        )
                      : currentLocation.startsWith('/wishlist')
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              lang == 'km' ? 'បញ្ជីចង់បាន' : 'Wishlist',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                                color: titleColor,
                              ),
                            ),
                            if (wishlistCount > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  '$wishlistCount',
                                  style: const TextStyle(
                                    color: Color(0xFF2563EB),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        )
                      : Text(
                          pageTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            color: titleColor,
                          ),
                        ),
                  actions: [
                    if (isWide) ...[
                      _HeaderNavPill(
                        label: strings.home,
                        active: _isActiveRoute('/'),
                        onTap: () => context.go('/'),
                      ),
                      _HeaderNavPill(
                        label: strings.shop,
                        active: _isActiveRoute('/shop'),
                        onTap: () => context.go('/shop'),
                      ),
                      _HeaderNavPill(
                        label: wishlistCount > 0
                            ? '${strings.wishlist} ($wishlistCount)'
                            : strings.wishlist,
                        active: _isActiveRoute('/wishlist'),
                        onTap: () => context.go('/wishlist'),
                      ),
                      _HeaderNavPill(
                        label: cartCount > 0
                            ? '${strings.cart} ($cartCount)'
                            : strings.cart,
                        active:
                            _isActiveRoute('/cart') ||
                            _isActiveRoute('/checkout'),
                        onTap: () => context.go('/cart'),
                      ),
                      _HeaderNavPill(
                        label: strings.settings,
                        active:
                            _isActiveRoute('/settings') ||
                            _isActiveRoute('/auth') ||
                            _isActiveRoute('/orders'),
                        onTap: () => context.go('/settings'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () =>
                            ref.read(langProvider.notifier).toggle(),
                        child: Text(
                          lang == 'km' ? 'EN' : 'ខ្មែរ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            ref.read(themeModeProvider.notifier).toggle(),
                        icon: Icon(
                          themeMode == ThemeMode.dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          color: iconColor,
                          size: 20,
                        ),
                      ),
                    ] else if (pageTitle == null) ...[
                      HomeWishlistButton(
                        count: ref.watch(wishlistProvider).length,
                        isDark: isDark,
                        onTap: () => context.go('/wishlist'),
                      ),
                      const SizedBox(width: 8),
                      HomeNotificationBellButton(
                        unreadCount: ref
                            .watch(notificationsProvider)
                            .unreadCount,
                        isDark: isDark,
                        iconColor: iconColor,
                        onTap: () => context.push('/notifications'),
                      ),
                      const SizedBox(width: 8),
                      HomeProfileAvatarButton(
                        avatar: ref.watch(customerProfileProvider).avatar,
                        initials: resolveProfileInitials(
                          ref.watch(customerProfileProvider).name,
                          ref.watch(authStateProvider)?.displayName,
                        ),
                        onTap: () => context.push('/edit-profile'),
                      ),
                      const SizedBox(width: 8),
                    ] else if (currentLocation.startsWith('/cart')) ...[
                      if (cartCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: TextButton(
                            onPressed: () {
                              const redColor = Color(0xFFEF4444);
                              final isKm = lang == 'km';
                              showDialog<void>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(
                                    isKm
                                        ? 'សម្អាតកន្ត្រកទំនិញ?'
                                        : 'Clear Cart?',
                                  ),
                                  content: Text(
                                    isKm
                                        ? 'តើអ្នកប្រាកដថាចង់លុបទំនិញទាំងអស់ចេញពីកន្ត្រកមែនទេ?'
                                        : 'Are you sure you want to remove all items from your cart?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: Text(isKm ? 'បោះបង់' : 'Cancel'),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: redColor,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(0, 40),
                                      ),
                                      onPressed: () {
                                        ref.read(cartProvider.notifier).clear();
                                        Navigator.pop(ctx);
                                      },
                                      child: Text(
                                        isKm ? 'លុបទាំងអស់' : 'Clear All',
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFEF4444),
                              backgroundColor: const Color(0xFFEF4444)
                                  .withValues(alpha: 0.08),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              lang == 'km' ? 'សម្អាតទាំងអស់' : 'Clear All',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                    ] else if (currentLocation.startsWith('/wishlist')) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => ref
                              .read(wishlistGridViewProvider.notifier)
                              .toggle(),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              ref.watch(wishlistGridViewProvider)
                                  ? Icons.menu_rounded
                                  : Icons.grid_view_rounded,
                              size: 20,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                    ] else if (currentLocation.startsWith('/shop')) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () =>
                              ref.read(shopGridViewProvider.notifier).toggle(),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFF5F3FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              ref.watch(shopGridViewProvider)
                                  ? Icons.menu_rounded
                                  : Icons.grid_view_rounded,
                              size: 20,
                              color: isDark
                                  ? titleColor
                                  : const Color(0xFF7C3AED),
                            ),
                          ),
                        ),
                      ),
                    ] else if (currentLocation.startsWith('/settings')) ...[
                      const SizedBox(width: 48),
                    ] else ...[
                      IconButton(
                        onPressed: () => context.go('/shop'),
                        icon: Icon(Icons.search, size: 22, color: iconColor),
                      ),
                    ],
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: isWide
          ? null
          : Container(
              decoration: BoxDecoration(
                color: headerBg,
                border: Border(top: BorderSide(color: borderColor)),
              ),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex(),
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                backgroundColor: headerBg,
                selectedItemColor: theme.colorScheme.primary,
                unselectedItemColor: theme.textTheme.bodySmall?.color
                    ?.withValues(alpha: 0.6),
                selectedLabelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                onTap: (index) {
                  switch (index) {
                    case 0:
                      context.go('/');
                    case 1:
                      context.go('/shop');
                    case 2:
                      context.go('/cart');
                    case 3:
                      context.go('/wishlist');
                    case 4:
                      context.go('/settings');
                  }
                },
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.home_outlined),
                    activeIcon: const Icon(Icons.home),
                    label: strings.home,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.storefront_outlined),
                    activeIcon: const Icon(Icons.storefront),
                    label: strings.shop,
                  ),
                  BottomNavigationBarItem(
                    icon: Badge(
                      isLabelVisible: cartCount > 0,
                      label: Text('$cartCount'),
                      child: const Icon(Icons.shopping_bag_outlined),
                    ),
                    activeIcon: Badge(
                      isLabelVisible: cartCount > 0,
                      label: Text('$cartCount'),
                      child: const Icon(Icons.shopping_bag),
                    ),
                    label: strings.cart,
                  ),
                  BottomNavigationBarItem(
                    icon: Badge(
                      isLabelVisible: wishlistCount > 0,
                      label: Text('$wishlistCount'),
                      child: const Icon(Icons.favorite_outline),
                    ),
                    activeIcon: Badge(
                      isLabelVisible: wishlistCount > 0,
                      label: Text('$wishlistCount'),
                      child: const Icon(Icons.favorite),
                    ),
                    label: strings.wishlist,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.settings_outlined),
                    activeIcon: const Icon(Icons.settings),
                    label: strings.settings,
                  ),
                ],
              ),
            ),
    );
  }
}

class _HeaderNavPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _HeaderNavPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? theme.colorScheme.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ),
      ),
    );
  }
}
