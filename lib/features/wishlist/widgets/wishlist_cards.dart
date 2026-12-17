import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../../core/widgets/product_image.dart';
import '../../products/product_model.dart';

class WishlistFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color cardBg;
  final Color cardBorder;
  final VoidCallback onTap;

  const WishlistFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.cardBg,
    required this.cardBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const blueAccent = Color(0xFF2563EB);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? blueAccent.withValues(alpha: 0.1) : cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? blueAccent : cardBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? blueAccent : null,
          ),
        ),
      ),
    );
  }
}

class WishlistGridCard extends StatelessWidget {
  final Product product;
  final String lang;
  final CurrencyDisplayMode currencyMode;
  final Color cardBg;
  final Color cardBorder;
  final Color chipBg;
  final bool alertEnabled;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final VoidCallback onMoveToCart;
  final VoidCallback onToggleNotify;

  const WishlistGridCard({
    super.key,
    required this.product,
    required this.lang,
    required this.currencyMode,
    required this.cardBg,
    required this.cardBorder,
    required this.chipBg,
    required this.alertEnabled,
    required this.onTap,
    required this.onRemove,
    required this.onMoveToCart,
    required this.onToggleNotify,
  });

  @override
  Widget build(BuildContext context) {
    final isKm = lang == 'km';
    final isOutOfStock = product.stock <= 0;
    final isLowStock = product.stock > 0 && product.stock <= 3;
    final hasDrop =
        product.oldPrice != null && product.oldPrice! > product.price;
    const blueAccent = Color(0xFF2563EB);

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
                  if (hasDrop)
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
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: onRemove,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite,
                          size: 16,
                          color: Color(0xFFEF4444),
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
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: isOutOfStock
                        ? TextButton.icon(
                            onPressed: onToggleNotify,
                            style: TextButton.styleFrom(
                              backgroundColor: chipBg,
                              minimumSize: const Size(0, 32),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            icon: Icon(
                              alertEnabled
                                  ? Icons.notifications_active
                                  : Icons.notifications_none,
                              size: 15,
                            ),
                            label: Text(
                              alertEnabled
                                  ? (isKm ? 'បានដាក់ការជូនដំណឹង' : 'Alert Set')
                                  : (isKm ? 'ជូនដំណឹងខ្ញុំ' : 'Notify Me'),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: onMoveToCart,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 32),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              isKm ? 'ដាក់ចូលកន្ត្រក' : 'Move to Cart',
                              style: const TextStyle(fontSize: 11.5),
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

class WishlistListCard extends StatelessWidget {
  final Product product;
  final String lang;
  final CurrencyDisplayMode currencyMode;
  final Color cardBg;
  final Color cardBorder;
  final String board;
  final bool alertEnabled;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final VoidCallback onMoveToCart;
  final VoidCallback onToggleNotify;

  const WishlistListCard({
    super.key,
    required this.product,
    required this.lang,
    required this.currencyMode,
    required this.cardBg,
    required this.cardBorder,
    required this.board,
    required this.alertEnabled,
    required this.onTap,
    required this.onRemove,
    required this.onMoveToCart,
    required this.onToggleNotify,
  });

  @override
  Widget build(BuildContext context) {
    final isKm = lang == 'km';
    final isOutOfStock = product.stock <= 0;
    const blueAccent = Color(0xFF2563EB);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cardBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 96,
                height: 96,
                color: const Color(0xFFF1F5F9),
                child: ProductImage(source: product.image, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.localizedCategory(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: blueAccent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              product.localizedName(lang),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              product.localizedColor(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onRemove,
                        icon: const Icon(
                          Icons.favorite,
                          size: 20,
                          color: Color(0xFFEF4444),
                        ),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          formatPrice(product.price, currencyMode),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      isOutOfStock
                          ? OutlinedButton(
                              onPressed: onToggleNotify,
                              style: OutlinedButton.styleFrom(
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                alertEnabled ? 'Alert Set' : 'Notify Me',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : FilledButton(
                              onPressed: onMoveToCart,
                              style: FilledButton.styleFrom(
                                backgroundColor: blueAccent,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                minimumSize: const Size(0, 32),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                isKm ? 'ដាក់កន្ត្រក' : 'Move to Cart',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                    ],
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
