import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/product_image.dart';
import '../product_model.dart';

void showProductDetailModal(
  BuildContext context,
  WidgetRef ref,
  Product product,
) {
  final lang = ref.read(langProvider);
  final currencyMode = ref.read(currencyModeProvider);
  final strings = AppStrings(lang);
  final catLower = product.category.toLowerCase();
  final sizes = catLower.contains('shoe')
      ? const ['39', '40', '41', '42', '43']
      : catLower.contains('cloth') || catLower.contains('apparel')
      ? const ['S', 'M', 'L', 'XL']
      : const ['Free Size'];
  var selectedSize = sizes.length > 1 ? sizes[1] : sizes.first;
  int quantity = 1;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ProductImage(
                source: product.image,
                height: 220,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              product.localizedCategory(lang),
              style: TextStyle(color: Theme.of(ctx).colorScheme.primary),
            ),
            const SizedBox(height: 4),
            Text(
              product.localizedName(lang),
              style: Theme.of(ctx).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  formatPrice(product.price, currencyMode),
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                ),
                if (product.oldPrice != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    formatPrice(product.oldPrice!, currencyMode),
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: Theme.of(ctx).textTheme.bodySmall?.color
                          ?.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                Chip(
                  label: Text(
                    '${strings.colorLabel}: ${product.localizedColor(lang)}',
                  ),
                ),
                Chip(label: Text('${strings.stockLabel}: ${product.stock}')),
              ],
            ),
            const SizedBox(height: 8),
            Text(product.localizedDescription(lang)),
            const SizedBox(height: 14),
            Text(
              lang == 'km' ? 'ជ្រើសរើសទំហំ (Size)' : 'Select Size',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sizes.map((sz) {
                final active = sz == selectedSize;
                return ChoiceChip(
                  label: Text(
                    sz,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : null,
                    ),
                  ),
                  selected: active,
                  selectedColor: const Color(0xFF2563EB),
                  onSelected: (_) => setModalState(() => selectedSize = sz),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  strings.quantityLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 12),
                IconButton.outlined(
                  onPressed: quantity > 1
                      ? () => setModalState(() => quantity--)
                      : null,
                  icon: const Icon(Icons.remove, size: 18),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '$quantity',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton.outlined(
                  onPressed: () => setModalState(() => quantity++),
                  icon: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(cartProvider.notifier)
                      .add(product, quantity: quantity);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${product.localizedName(lang)} ($selectedSize · x$quantity) — ${strings.addToBag}',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: Text(strings.addToBag),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
