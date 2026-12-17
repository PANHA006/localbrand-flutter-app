import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../../core/widgets/product_image.dart';
import '../../products/product_model.dart';

class CartCrossSellShelf extends StatelessWidget {
  final List<Product> products;
  final CurrencyDisplayMode currencyMode;
  final bool isKm;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onSeeMore;
  final ValueChanged<Product> onAddProduct;

  const CartCrossSellShelf({
    super.key,
    required this.products,
    required this.currencyMode,
    required this.isKm,
    required this.cardBg,
    required this.borderColor,
    required this.onSeeMore,
    required this.onAddProduct,
  });

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isKm ? 'អ្នកប្រហែលជាចូលចិត្ត' : 'You Might Like',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            TextButton(
              onPressed: onSeeMore,
              child: Text(
                isKm ? 'បន្ថែមរហ័ស' : 'Quick Add',
                style: const TextStyle(
                  color: _royalBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 244,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];
              final title = isKm && product.nameKm.isNotEmpty
                  ? product.nameKm
                  : product.name;
              final color = isKm && product.colorKm.isNotEmpty
                  ? product.colorKm
                  : product.color;

              return Container(
                width: 150,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 112,
                        child: ProductImage(
                          source: product.image,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    if (color.trim().isNotEmpty)
                      Text(
                        color,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatPrice(product.price, currencyMode),
                            style: const TextStyle(
                              color: _royalBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF6FF),
                            foregroundColor: _royalBlue,
                            elevation: 0,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            minimumSize: const Size(0, 30),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          onPressed: () => onAddProduct(product),
                          child: const Text(
                            '+ Add',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
