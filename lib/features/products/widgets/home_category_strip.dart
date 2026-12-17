import 'package:material_ui/material_ui.dart';

class HomeCategoryOption {
  final String key;
  final String labelKm;
  final String labelEn;
  final IconData icon;
  final Color accent;
  final Color tint;

  const HomeCategoryOption({
    required this.key,
    required this.labelKm,
    required this.labelEn,
    required this.icon,
    required this.accent,
    required this.tint,
  });
}

class HomeCategoryStrip extends StatelessWidget {
  final String selectedCategory;
  final bool isKm;
  final ValueChanged<String> onSelect;
  final VoidCallback onViewAll;

  const HomeCategoryStrip({
    super.key,
    required this.selectedCategory,
    required this.isKm,
    required this.onSelect,
    required this.onViewAll,
  });

  static const options = [
    HomeCategoryOption(
      key: 'All',
      labelKm: 'ទាំងអស់',
      labelEn: 'All',
      icon: Icons.grid_view_rounded,
      accent: Color(0xFF2563EB),
      tint: Color(0xFFEFF6FF),
    ),
    HomeCategoryOption(
      key: 'Clothing',
      labelKm: 'សម្លៀកបំពាក់',
      labelEn: 'Clothing',
      icon: Icons.checkroom_rounded,
      accent: Color(0xFF7C3AED),
      tint: Color(0xFFF5F3FF),
    ),
    HomeCategoryOption(
      key: 'Shoes',
      labelKm: 'ស្បែកជើង',
      labelEn: 'Shoes',
      icon: Icons.directions_run_rounded,
      accent: Color(0xFFEA580C),
      tint: Color(0xFFFFF7ED),
    ),
    HomeCategoryOption(
      key: 'Accessories',
      labelKm: 'គ្រឿងតុបតែង',
      labelEn: 'Accessories',
      icon: Icons.card_giftcard_rounded,
      accent: Color(0xFF059669),
      tint: Color(0xFFECFDF5),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                isKm ? 'ប្រភេទទំនិញ (Categories)' : 'Categories',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                ),
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: Text(
                isKm ? 'ទាំងអស់' : 'View all',
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _CategoryTile(
                  option: options[i],
                  selected: selectedCategory == options[i].key,
                  isKm: isKm,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  onTap: () => onSelect(options[i].key),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final HomeCategoryOption option;
  final bool selected;
  final bool isKm;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.option,
    required this.selected,
    required this.isKm,
    required this.cardBg,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? option.accent : cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? option.accent : borderColor),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.2)
                    : option.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                option.icon,
                color: selected ? Colors.white : option.accent,
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isKm ? option.labelKm : option.labelEn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
