import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/cambodia_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/catalog_states.dart';
import '../../core/widgets/product_image.dart';
import '../products/product_model.dart';
import '../products/product_repository.dart';
import 'widgets/wishlist_cards.dart';
import 'widgets/wishlist_empty_view.dart';
import 'widgets/wishlist_sections.dart';

enum _WishlistSort { recent, priceLow, priceHigh }

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  final List<String> _boards = ['All', 'Desk Setup', 'Daily Style', 'Home'];
  String _activeBoard = 'All';
  bool _onlyPriceDrops = false;
  bool _onlyInStock = false;
  _WishlistSort _sort = _WishlistSort.recent;

  final Map<int, String> _itemBoards = {};
  final Set<int> _restockAlerts = {};

  String _boardFor(Product p) {
    if (_itemBoards.containsKey(p.id)) return _itemBoards[p.id]!;
    switch (p.category) {
      case 'Bags':
      case 'Shoes':
      case 'Clothing':
      case 'Accessories':
        return 'Daily Style';
      case 'Travel':
        return 'Desk Setup';
      default:
        return 'Home';
    }
  }

  int _countForBoard(List<Product> savedItems, String board) {
    if (board == 'All') return savedItems.length;
    return savedItems.where((p) => _boardFor(p) == board).length;
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final isKm = lang == 'km';
    final currencyMode = ref.watch(currencyModeProvider);
    final strings = AppStrings(lang);
    final wishlistIds = ref.watch(wishlistProvider);
    final isGridView = ref.watch(wishlistGridViewProvider);
    final catalogAsync = ref.watch(catalogProvider);
    final allProducts = catalogAsync.value?.products ?? const <Product>[];

    // បើមានទំនិញដែលបានរក្សាទុក តែកាតាឡុកមិនទាន់ load → បង្ហាញ loading ជំនួស "ទទេ"
    if (!catalogAsync.hasValue && wishlistIds.isNotEmpty) {
      if (catalogAsync.hasError) {
        return CatalogErrorView(
          error: catalogAsync.error!,
          isKm: isKm,
          onRetry: () => ref.invalidate(catalogProvider),
        );
      }
      return CatalogLoadingView(isKm: isKm);
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    final chipBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    const blueAccent = Color(0xFF2563EB);

    final savedItems = allProducts
        .where((p) => wishlistIds.contains(p.id))
        .toList();

    if (savedItems.isEmpty) {
      return WishlistEmptyView(
        pageBg: pageBg,
        title: strings.wishlistEmpty,
        buttonLabel: strings.browseShop,
      );
    }

    final dropItems = savedItems
        .where((p) => p.oldPrice != null && p.oldPrice! > p.price)
        .toList();
    final maxDrop = dropItems.fold<double>(
      0.0,
      (best, p) =>
          (p.oldPrice! - p.price) > best ? (p.oldPrice! - p.price) : best,
    );

    final filtered = savedItems.where((p) {
      if (_activeBoard != 'All' && _boardFor(p) != _activeBoard) return false;
      if (_onlyPriceDrops && !(p.oldPrice != null && p.oldPrice! > p.price)) {
        return false;
      }
      if (_onlyInStock && p.stock <= 0) return false;
      return true;
    }).toList();

    if (_sort == _WishlistSort.priceLow) {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sort == _WishlistSort.priceHigh) {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    }

    final inStockFiltered = filtered.where((p) => p.stock > 0).toList();
    final totalInStockValue = inStockFiltered.fold(
      0.0,
      (sum, p) => sum + p.price,
    );

    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 1100 ? 4 : (width >= 700 ? 3 : 2);

    return Container(
      color: pageBg,
      child: Column(
        children: [
          // Top Collection Boards Bar
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(bottom: BorderSide(color: cardBorder)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ..._boards.map((board) {
                        final selected = _activeBoard == board;
                        final label = board == 'All' && isKm
                            ? 'ទាំងអស់'
                            : board;
                        final count = _countForBoard(savedItems, board);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _activeBoard = board),
                            borderRadius: BorderRadius.circular(99),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? blueAccent : chipBg,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected ? Colors.white : null,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Colors.white.withValues(alpha: 0.22)
                                          : cardBg,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: selected
                                            ? Colors.white
                                            : Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      InkWell(
                        onTap: () => _openCreateBoardDialog(context, isKm),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: blueAccent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: blueAccent.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add,
                                size: 15,
                                color: blueAccent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isKm ? 'ថ្មី' : 'New',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: blueAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _openShareSheet(context, savedItems, isKm),
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Icon(Icons.share_outlined, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price Drop Banner
                      if (dropItems.isNotEmpty) ...[
                        WishlistPriceDropBanner(
                          dropCount: dropItems.length,
                          maxDropUsd: maxDrop,
                          currencyMode: currencyMode,
                          isKm: isKm,
                          onlyPriceDrops: _onlyPriceDrops,
                          onToggleDrops: () => setState(
                            () => _onlyPriceDrops = !_onlyPriceDrops,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Filter & Sort Row
                      Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  WishlistFilterPill(
                                    label: isKm ? 'ទាំងអស់' : 'All',
                                    selected: !_onlyPriceDrops && !_onlyInStock,
                                    cardBg: cardBg,
                                    cardBorder: cardBorder,
                                    onTap: () => setState(() {
                                      _onlyPriceDrops = false;
                                      _onlyInStock = false;
                                    }),
                                  ),
                                  const SizedBox(width: 8),
                                  WishlistFilterPill(
                                    label: isKm ? 'បញ្ចុះតម្លៃ' : 'Price Drops',
                                    selected: _onlyPriceDrops,
                                    cardBg: cardBg,
                                    cardBorder: cardBorder,
                                    onTap: () => setState(
                                      () => _onlyPriceDrops = !_onlyPriceDrops,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  WishlistFilterPill(
                                    label: isKm ? 'មានក្នុងស្តុក' : 'In Stock',
                                    selected: _onlyInStock,
                                    cardBg: cardBg,
                                    cardBorder: cardBorder,
                                    onTap: () => setState(
                                      () => _onlyInStock = !_onlyInStock,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _sort =
                                    _WishlistSort.values[(_sort.index + 1) %
                                        _WishlistSort.values.length];
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: cardBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.sort_rounded,
                                    size: 15,
                                    color: blueAccent,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _sortLabel(_sort, isKm),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: cardBorder),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.filter_list_off_rounded,
                                size: 42,
                                color: blueAccent,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isKm
                                    ? 'គ្មានទំនិញត្រូវតាមតម្រងទេ'
                                    : 'No saved items match these filters',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => setState(() {
                                  _activeBoard = 'All';
                                  _onlyPriceDrops = false;
                                  _onlyInStock = false;
                                }),
                                child: Text(
                                  isKm ? 'បង្ហាញទាំងអស់' : 'Reset Filters',
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (isGridView)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.65,
                              ),
                          itemBuilder: (context, index) => WishlistGridCard(
                            product: filtered[index],
                            lang: lang,
                            currencyMode: currencyMode,
                            cardBg: cardBg,
                            cardBorder: cardBorder,
                            chipBg: chipBg,
                            alertEnabled: _restockAlerts.contains(
                              filtered[index].id,
                            ),
                            onTap: () => _openQuickViewSheet(
                              context,
                              filtered[index],
                              lang,
                              currencyMode,
                            ),
                            onRemove: () => ref
                                .read(wishlistProvider.notifier)
                                .toggle(filtered[index].id),
                            onMoveToCart: () => _moveSingleToCart(
                              context,
                              filtered[index],
                              lang,
                            ),
                            onToggleNotify: () => setState(() {
                              final id = filtered[index].id;
                              if (_restockAlerts.contains(id)) {
                                _restockAlerts.remove(id);
                              } else {
                                _restockAlerts.add(id);
                              }
                            }),
                          ),
                        )
                      else
                        Column(
                          children: filtered
                              .map(
                                (p) => WishlistListCard(
                                  product: p,
                                  lang: lang,
                                  currencyMode: currencyMode,
                                  cardBg: cardBg,
                                  cardBorder: cardBorder,
                                  board: _boardFor(p),
                                  alertEnabled: _restockAlerts.contains(p.id),
                                  onTap: () => _openQuickViewSheet(
                                    context,
                                    p,
                                    lang,
                                    currencyMode,
                                  ),
                                  onRemove: () => ref
                                      .read(wishlistProvider.notifier)
                                      .toggle(p.id),
                                  onMoveToCart: () =>
                                      _moveSingleToCart(context, p, lang),
                                  onToggleNotify: () => setState(() {
                                    if (_restockAlerts.contains(p.id)) {
                                      _restockAlerts.remove(p.id);
                                    } else {
                                      _restockAlerts.add(p.id);
                                    }
                                  }),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Sticky Bottom Bulk Action Bar
          if (inStockFiltered.isNotEmpty)
            WishlistBulkActionBar(
              itemCount: inStockFiltered.length,
              totalInStockUsd: totalInStockValue,
              currencyMode: currencyMode,
              isKm: isKm,
              cardBg: cardBg,
              cardBorder: cardBorder,
              onAddAll: () {
                for (final p in inStockFiltered) {
                  ref.read(cartProvider.notifier).add(p);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isKm
                          ? 'បានបន្ថែមទំនិញ ${inStockFiltered.length} ទៅកន្ត្រក'
                          : 'Added ${inStockFiltered.length} items to Cart',
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String _sortLabel(_WishlistSort sort, bool isKm) {
    switch (sort) {
      case _WishlistSort.recent:
        return isKm ? 'ថ្មីៗ' : 'Recent';
      case _WishlistSort.priceLow:
        return isKm ? 'ថោក → ថ្លៃ' : 'Low → High';
      case _WishlistSort.priceHigh:
        return isKm ? 'ថ្លៃ → ថោក' : 'High → Low';
    }
  }

  void _moveSingleToCart(BuildContext context, Product product, String lang) {
    ref.read(cartProvider.notifier).add(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          lang == 'km'
              ? 'បានបញ្ចូល "${product.localizedName(lang)}" ទៅកន្ត្រក'
              : 'Moved "${product.localizedName(lang)}" to Cart',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openCreateBoardDialog(BuildContext context, bool isKm) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isKm ? 'បង្កើតបញ្ជីថ្មី' : 'New Collection Board'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isKm ? 'ឧ. Travel Essentials' : 'e.g. Travel Essentials',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isKm ? 'បោះបង់' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty && !_boards.contains(name)) {
                setState(() {
                  _boards.add(name);
                  _activeBoard = name;
                });
              }
              Navigator.pop(ctx);
            },
            child: Text(isKm ? 'បង្កើត' : 'Create'),
          ),
        ],
      ),
    );
  }

  void _openQuickViewSheet(
    BuildContext context,
    Product product,
    String lang,
    CurrencyDisplayMode currencyMode,
  ) {
    final isKm = lang == 'km';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final currentBoard = _boardFor(product);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: ProductImage(
                        source: product.image,
                        width: 84,
                        height: 84,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.localizedCategory(lang).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            product.localizedName(lang),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatPrice(product.price, currencyMode),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(product.localizedDescription(lang)),
                const SizedBox(height: 16),
                Text(
                  isKm ? 'រក្សាទុកក្នុងបញ្ជី (Board)' : 'Collection Board',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _boards.where((b) => b != 'All').map((board) {
                    return ChoiceChip(
                      label: Text(board),
                      selected: currentBoard == board,
                      onSelected: (_) {
                        setState(() => _itemBoards[product.id] = board);
                        setSheetState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          ref
                              .read(wishlistProvider.notifier)
                              .toggle(product.id);
                          Navigator.pop(ctx);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFEF4444),
                        ),
                        child: Text(isKm ? 'ដកចេញ' : 'Remove'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: product.stock <= 0
                            ? null
                            : () {
                                Navigator.pop(ctx);
                                _moveSingleToCart(context, product, lang);
                              },
                        child: Text(isKm ? 'ដាក់ចូលកន្ត្រក' : 'Move to Cart'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openShareSheet(BuildContext context, List<Product> items, bool isKm) {
    final ids = items.map((e) => e.id).join(',');
    final shareUrl = 'https://localbrand.app/wishlist?items=$ids';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isKm ? 'ចែករំលែកបញ្ជីចង់បាន' : 'Share Wishlist',
              style: Theme.of(ctx).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      shareUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: shareUrl));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isKm
                                ? 'បានចម្លងតំណរួចរាល់'
                                : 'Wishlist link copied!',
                          ),
                        ),
                      );
                    },
                    child: Text(isKm ? 'ចម្លង' : 'Copy'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
