import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../../core/widgets/product_image.dart';
import '../product_model.dart';

class HomeFlashDealsShelf extends StatelessWidget {
  final List<Product> deals;
  final String countdownText;
  final CurrencyDisplayMode currencyMode;
  final bool isKm;
  final ValueChanged<Product> onTapProduct;

  const HomeFlashDealsShelf({
    super.key,
    required this.deals,
    required this.countdownText,
    required this.currencyMode,
    required this.isKm,
    required this.onTapProduct,
  });

  @override
  Widget build(BuildContext context) {
    if (deals.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1E1B2E), Color(0xFF2A1822)]
              : const [Color(0xFFFFFBEB), Color(0xFFFFF1F2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF3F2B38) : const Color(0xFFFDE68A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF97316), Color(0xFFE11D48)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isKm ? 'បញ្ចុះតម្លៃពិសេស 🔥' : 'Flash Deals 🔥',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      isKm ? 'ចំនួនមានកំណត់!' : 'Limited stock!',
                      style: const TextStyle(
                        color: Color(0xFFE11D48),
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  countdownText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: deals.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final p = deals[index];
                final pctOff = (p.oldPrice != null && p.oldPrice! > p.price)
                    ? (((p.oldPrice! - p.price) / p.oldPrice!) * 100).round()
                    : 0;
                final stockRatio = (p.stock / 10).clamp(0.15, 1.0);

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onTapProduct(p),
                  child: Container(
                    width: 154,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFFEE2E2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: double.infinity,
                                height: 112,
                                child: ProductImage(
                                  source: p.image,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (pctOff > 0)
                              Positioned(
                                top: 6,
                                left: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE11D48),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    '-$pctOff%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.localizedName(isKm ? 'km' : 'en'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              formatPrice(p.price, currencyMode),
                              style: const TextStyle(
                                color: Color(0xFFE11D48),
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                              ),
                            ),
                            if (p.oldPrice != null) ...[
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  formatPrice(p.oldPrice!, currencyMode),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    decoration: TextDecoration.lineThrough,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: stockRatio,
                                  minHeight: 5,
                                  backgroundColor: const Color(0xFFFEE2E2),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFFF97316),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isKm ? 'នៅសល់ ${p.stock}' : '${p.stock} left',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
