import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../../core/widgets/product_image.dart';
import '../data/cart_models.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final bool isKm;
  final CurrencyDisplayMode currencyMode;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onRemove;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const CartItemCard({
    super.key,
    required this.item,
    required this.isKm,
    required this.currencyMode,
    required this.cardBg,
    required this.borderColor,
    required this.onRemove,
    required this.onDecrement,
    required this.onIncrement,
  });

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final categoryText = isKm && p.categoryKm.isNotEmpty
        ? p.categoryKm
        : p.category;
    final titleText = isKm && p.nameKm.isNotEmpty ? p.nameKm : p.name;
    final colorText = isKm && p.colorKm.isNotEmpty ? p.colorKm : p.color;
    final lineTotal = p.price * item.quantity;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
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
              width: 94,
              height: 96,
              color: const Color(0xFFF1F5F9),
              child: ProductImage(source: p.image, fit: BoxFit.cover),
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
                            categoryText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _royalBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            titleText,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              height: 1.25,
                            ),
                          ),
                          if (colorText.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              colorText,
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
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 30,
                        minHeight: 30,
                      ),
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatPrice(lineTotal, currencyMode),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16.5,
                        ),
                      ),
                    ),
                    _CircleStepButton(
                      icon: Icons.remove_rounded,
                      filled: false,
                      onTap: onDecrement,
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    _CircleStepButton(
                      icon: Icons.add_rounded,
                      filled: true,
                      onTap: onIncrement,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleStepButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _CircleStepButton({
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? const Color(0xFF2563EB) : Colors.transparent,
      shape: CircleBorder(
        side: filled
            ? BorderSide.none
            : const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: filled ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
