import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/cambodia_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/catalog_states.dart';
import '../../core/widgets/product_card.dart';
import 'product_model.dart';
import 'product_repository.dart';
import 'widgets/home_category_strip.dart';
import 'widgets/home_flash_deals_shelf.dart';
import 'widgets/home_hero_carousel.dart';
import 'widgets/product_detail_sheet.dart';

enum _MoodFilter { all, under15, newArrivals, onSale }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedCategory = 'All';
  _MoodFilter _mood = _MoodFilter.all;
  String _search = '';
  String _sort = 'featured';
  int _secondsLeft = 2 * 3600 + 14 * 60 + 55;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _secondsLeft = _secondsLeft > 0
            ? _secondsLeft - 1
            : 2 * 3600 + 14 * 60 + 55;
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatCountdown(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _cycleSort(AppStrings strings) {
    setState(() {
      if (_sort == 'featured') {
        _sort = 'low-high';
      } else if (_sort == 'low-high') {
        _sort = 'high-low';
      } else {
        _sort = 'featured';
      }
    });
    final label = _sort == 'featured'
        ? strings.sortFeatured
        : (_sort == 'low-high' ? strings.sortLowHigh : strings.sortHighLow);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label), duration: const Duration(seconds: 1)),
    );
  }

  List<Product> _filterProducts(List<Product> products) {
    final q = _search.trim().toLowerCase();
    final filtered = products.where((p) {
      final matchesCat =
          _selectedCategory == 'All' ||
          p.category.toLowerCase() == _selectedCategory.toLowerCase();
      if (!matchesCat) return false;

      final matchesMood = switch (_mood) {
        _MoodFilter.all => true,
        _MoodFilter.under15 => p.price < 15.0,
        _MoodFilter.newArrivals =>
          p.tag.toLowerCase().contains('new') || p.tagKm.contains('ថ្មី'),
        _MoodFilter.onSale => p.oldPrice != null && p.oldPrice! > p.price,
      };
      if (!matchesMood) return false;

      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.nameKm.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.categoryKm.toLowerCase().contains(q);
    }).toList();

    if (_sort == 'low-high') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sort == 'high-low') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final isKm = lang == 'km';
    final strings = AppStrings(lang);
    final currencyMode = ref.watch(currencyModeProvider);
    final catalogAsync = ref.watch(catalogProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);

    return Container(
      color: pageBg,
      child: catalogAsync.when(
        loading: () => CatalogLoadingView(isKm: isKm),
        error: (err, _) => CatalogErrorView(
          error: err,
          isKm: isKm,
          onRetry: () => ref.invalidate(catalogProvider),
        ),
        data: (catalog) {
          final allProducts = catalog.products;
          final flashDeals = allProducts
              .where((p) => p.oldPrice != null && p.oldPrice! > p.price)
              .take(6)
              .toList();
          final filtered = _filterProducts(allProducts);
          final featuredImg = allProducts.isNotEmpty
              ? allProducts.first.image
              : null;

          final width = MediaQuery.sizeOf(context).width;
          final crossAxisCount = width >= 960
              ? 4
              : width >= 620
              ? 3
              : 2;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(catalogProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                if (catalog.isFallback) ...[
                  FallbackDataBanner(isKm: isKm),
                  const SizedBox(height: 10),
                ],

                // Search Bar + Quick Sort
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _search = v),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF0F1C38)
                              : Colors.white,
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                          ),
                          hintText: isKm
                              ? 'ស្វែងរកអាវយឺត, ស្បែកជើង, មួក...'
                              : 'Search tees, shoes, caps...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        minimumSize: const Size(46, 46),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => _cycleSort(strings),
                      child: const Icon(Icons.sort_rounded, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Swipeable Multi-Color Hero Carousel
                HomeHeroCarousel(
                  isKm: isKm,
                  featuredImage: featuredImg,
                  onShopTap: () => context.go('/shop'),
                  onShoesTap: () => setState(() => _selectedCategory = 'Shoes'),
                  onCopyWelcome10: () {
                    Clipboard.setData(
                      const ClipboardData(text: kSupportedCouponCode),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isKm
                              ? 'បានចម្លងកូដ $kSupportedCouponCode'
                              : 'Copied $kSupportedCouponCode',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Color-Coded Category Strip
                HomeCategoryStrip(
                  selectedCategory: _selectedCategory,
                  isKm: isKm,
                  onSelect: (cat) => setState(() => _selectedCategory = cat),
                  onViewAll: () => context.go('/shop'),
                ),
                const SizedBox(height: 16),

                // Flash Deals Shelf
                if (flashDeals.isNotEmpty) ...[
                  HomeFlashDealsShelf(
                    deals: flashDeals,
                    countdownText: _formatCountdown(_secondsLeft),
                    currencyMode: currencyMode,
                    isKm: isKm,
                    onTapProduct: (p) =>
                        showProductDetailModal(context, ref, p),
                  ),
                  const SizedBox(height: 18),
                ],

                // Recommended Header + Count Pill
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isKm
                                ? 'ទំនិញណែនាំសម្រាប់អ្នក'
                                : 'Recommended for You',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            isKm
                                ? 'ពេញនិយម • តម្រៀបតាមការណែនាំ'
                                : 'Popular • Sorted by featured',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        isKm ? '${filtered.length} មុខ' : '${filtered.length}',
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Style Mood Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _MoodPill(
                        label: isKm ? '✨ ទាំងអស់' : '✨ All',
                        selected: _mood == _MoodFilter.all,
                        onTap: () => setState(() => _mood = _MoodFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _MoodPill(
                        label: isKm ? '💸 ក្រោម \$15' : '💸 Under \$15',
                        selected: _mood == _MoodFilter.under15,
                        onTap: () =>
                            setState(() => _mood = _MoodFilter.under15),
                      ),
                      const SizedBox(width: 8),
                      _MoodPill(
                        label: isKm ? '🆕 ម៉ូដថ្មី' : '🆕 New Arrivals',
                        selected: _mood == _MoodFilter.newArrivals,
                        onTap: () =>
                            setState(() => _mood = _MoodFilter.newArrivals),
                      ),
                      const SizedBox(width: 8),
                      _MoodPill(
                        label: isKm ? '🔥 បញ្ចុះតម្លៃ' : '🔥 On Sale',
                        selected: _mood == _MoodFilter.onSale,
                        onTap: () => setState(() => _mood = _MoodFilter.onSale),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Product Grid
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        isKm ? 'រកមិនឃើញទំនិញទេ' : 'No products found',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      return ProductCard(
                        product: product,
                        onTap: () =>
                            showProductDetailModal(context, ref, product),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MoodPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MoodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF0F172A)
              : (isDark ? const Color(0xFF0F1C38) : Colors.white),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? const Color(0xFF0F172A)
                : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
