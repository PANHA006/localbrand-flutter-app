import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';

/// បដាបង្ហាញទំនិញក្នុងបញ្ជីចង់បានដែលបានបញ្ចុះតម្លៃ។
class WishlistPriceDropBanner extends StatelessWidget {
  final int dropCount;
  final double maxDropUsd;
  final CurrencyDisplayMode currencyMode;
  final bool isKm;
  final bool onlyPriceDrops;
  final VoidCallback onToggleDrops;

  const WishlistPriceDropBanner({
    super.key,
    required this.dropCount,
    required this.maxDropUsd,
    required this.currencyMode,
    required this.isKm,
    required this.onlyPriceDrops,
    required this.onToggleDrops,
  });

  static const Color _blueAccent = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.trending_down_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm
                      ? 'ទំនិញ $dropCount បានបញ្ចុះតម្លៃ!'
                      : '$dropCount Saved Items Dropped in Price!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isKm
                      ? 'សន្សំរហូតដល់ ${formatPrice(maxDropUsd, currencyMode)} មុនអស់ស្តុក'
                      : 'Save up to ${formatPrice(maxDropUsd, currencyMode)} before stock runs out',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onToggleDrops,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _blueAccent,
              elevation: 0,
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: const StadiumBorder(),
            ),
            child: Text(
              onlyPriceDrops
                  ? (isKm ? 'បង្ហាញទាំងអស់' : 'Show All')
                  : (isKm ? 'មើលការបញ្ចុះ' : 'View Drops'),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// របារខាងក្រោមសម្រាប់បន្ថែមទំនិញមានស្តុកទាំងអស់ទៅកន្ត្រក។
class WishlistBulkActionBar extends StatelessWidget {
  final int itemCount;
  final double totalInStockUsd;
  final CurrencyDisplayMode currencyMode;
  final bool isKm;
  final Color cardBg;
  final Color cardBorder;
  final VoidCallback onAddAll;

  const WishlistBulkActionBar({
    super.key,
    required this.itemCount,
    required this.totalInStockUsd,
    required this.currencyMode,
    required this.isKm,
    required this.cardBg,
    required this.cardBorder,
    required this.onAddAll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: cardBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isKm ? 'សរុបទំនិញមានស្តុក' : 'In-Stock Total',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      formatPrice(totalInStockUsd, currencyMode),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  shape: const StadiumBorder(),
                ),
                onPressed: onAddAll,
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(
                  isKm
                      ? 'ដាក់ចូលកន្ត្រក ($itemCount)'
                      : 'Add All to Cart ($itemCount)',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
