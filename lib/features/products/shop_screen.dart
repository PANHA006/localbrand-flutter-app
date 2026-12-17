import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/catalog_states.dart';
import '../../core/widgets/product_card.dart';
import 'product_model.dart';
import 'product_repository.dart';
import 'widgets/product_detail_sheet.dart';
import 'widgets/shop_color_filter_bar.dart';
import 'widgets/shop_filter_sheet.dart';
import 'widgets/shop_header_controls.dart';
import 'widgets/shop_list_card.dart';
import 'widgets/shop_lookbook_strip.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedColor = 'All';
  String _search = '';
  String _sort = 'featured';
  double _maxPrice = 60.0;
  bool _onlySale = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _sortLabel(bool isKm) {
    return switch (_sort) {
      'low-high' => isKm ? 'ទាប → ខ្ពស់' : 'Low → High',
      'high-low' => isKm ? 'ខ្ពស់ → ទាប' : 'High → Low',
      _ => isKm ? 'ពេញនិយម' : 'Featured',
    };
  }

  String _sectionTitle(bool isKm) {
    if (_onlySale) return isKm ? 'ទំនិញបញ្ចុះតម្លៃ' : 'On Sale';
    return switch (_selectedCategory) {
      'Clothing' => isKm ? 'សម្លៀកបំពាក់' : 'Clothing',
      'Bags' => isKm ? 'កាតាប & កាបូប' : 'Bags',
      'Shoes' => isKm ? 'ស្បែកជើង' : 'Shoes',
      'Accessories' => isKm ? 'គ្រឿងតុបតែង' : 'Accessories',
      _ => isKm ? 'ទំនិញទាំងអស់' : 'All Products',
    };
  }

  List<Product> _filterProducts(List<Product> products) {
    final q = _search.trim().toLowerCase();
    final colorQ = _selectedColor.toLowerCase();

    final list = products.where((p) {
      if (_onlySale && !(p.oldPrice != null && p.oldPrice! > p.price)) {
        return false;
      }
      if (!_onlySale &&
          _selectedCategory != 'All' &&
          p.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_selectedColor != 'All' &&
          !p.color.toLowerCase().contains(colorQ) &&
          !p.colorKm.toLowerCase().contains(colorQ)) {
        return false;
      }
      if (p.price > _maxPrice) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.nameKm.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.categoryKm.toLowerCase().contains(q);
    }).toList();

    if (_sort == 'low-high') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sort == 'high-low') {
      list.sort((a, b) => b.price.compareTo(a.price));
    }
    return list;
  }

  Future<void> _openFilterSheet(bool isKm) async {
    final res = await showShopFilterSheet(
      context,
      isKm: isKm,
      currentSort: _sort,
      currentMaxPrice: _maxPrice,
      currentOnlySale: _onlySale,
    );
    if (res == null) return;
    setState(() {
      _sort = res.sort;
      _maxPrice = res.maxPrice;
      _onlySale = res.onlySale;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final isKm = lang == 'km';
    final isGridView = ref.watch(shopGridViewProvider);
    final catalogAsync = ref.watch(catalogProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
          final filtered = _filterProducts(catalog.products);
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
                ShopHeaderControls(
                  searchController: _searchCtrl,
                  onSearchChanged: (v) => setState(() => _search = v),
                  isKm: isKm,
                  sortLabel: _sortLabel(isKm),
                  onOpenSort: () => _openFilterSheet(isKm),
                ),
                const SizedBox(height: 12),
                ShopLookbookStrip(
                  selectedCategory: _selectedCategory,
                  onlySale: _onlySale,
                  isKm: isKm,
                  onSelectCategory: (cat) => setState(() {
                    _onlySale = false;
                    _selectedCategory = cat;
                  }),
                  onSelectSale: () => setState(() {
                    _onlySale = true;
                    _selectedCategory = 'All';
                  }),
                ),
                const SizedBox(height: 12),
                ShopColorFilterBar(
                  selectedColor: _selectedColor,
                  isKm: isKm,
                  onSelectColor: (c) => setState(() => _selectedColor = c),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      _sectionTitle(isKm),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _sortLabel(isKm),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F1C38) : Colors.white,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        isKm ? '${filtered.length} មុខ' : '${filtered.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            isKm ? 'រកមិនឃើញទំនិញទេ' : 'No products found',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _selectedCategory = 'All';
                                _selectedColor = 'All';
                                _search = '';
                                _sort = 'featured';
                                _maxPrice = 60.0;
                                _onlySale = false;
                              });
                            },
                            child: Text(
                              isKm ? 'សម្អាត Filter' : 'Reset filters',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (isGridView)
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
                  )
                else
                  Column(
                    children: [
                      for (final product in filtered) ...[
                        ShopListCard(
                          product: product,
                          lang: lang,
                          onTap: () =>
                              showProductDetailModal(context, ref, product),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
