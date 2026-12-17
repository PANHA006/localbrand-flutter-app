import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/products/product_model.dart';
import '../constants/cambodia_data.dart';
import '../l10n/app_strings.dart';
import '../providers/app_providers.dart';
import 'product_image.dart';

class ProductCard extends ConsumerWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    final isKm = lang == 'km';
    final currencyMode = ref.watch(currencyModeProvider);
    final strings = AppStrings(lang);
    final isWishlisted = ref.watch(wishlistProvider).contains(product.id);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const blueAccent = Color(0xFF2563EB);

    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    final hasDiscount =
        product.oldPrice != null && product.oldPrice! > product.price;
    final isOutOfStock = product.stock <= 0;
    final isLowStock = product.stock > 0 && product.stock <= 3;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProductImage(source: product.image),
                  if (hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: blueAccent,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '-${formatPrice(product.oldPrice! - product.price, currencyMode)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    )
                  else if (product.localizedTag(lang).isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: blueAccent.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          product.localizedTag(lang),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => ref
                          .read(wishlistProvider.notifier)
                          .toggle(product.id),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF334155),
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  if (isOutOfStock || isLowStock)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isOutOfStock
                              ? const Color(0xFF334155)
                              : const Color(0xFFD97706),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          isOutOfStock
                              ? (isKm ? 'អស់ពីស្តុក' : 'Out of Stock')
                              : (isKm
                                    ? 'នៅសល់ ${product.stock}'
                                    : 'Only ${product.stock} left'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.localizedCategory(lang).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: blueAccent,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.localizedName(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    product.localizedColor(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formatPrice(product.price, currencyMode),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      if (product.oldPrice != null)
                        Text(
                          formatPrice(product.oldPrice!, currencyMode),
                          style: TextStyle(
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: Tooltip(
                      message: strings.addToBag,
                      child: ElevatedButton(
                        onPressed: isOutOfStock
                            ? null
                            : () {
                                ref.read(cartProvider.notifier).add(product);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.localizedName(lang)} — ${strings.addToBag}',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          isOutOfStock
                              ? (isKm ? 'អស់ពីស្តុក' : 'Out of Stock')
                              : (isKm ? 'ដាក់ចូលកន្ត្រក' : strings.addToBag),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ),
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
