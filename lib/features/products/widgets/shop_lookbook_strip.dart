import 'package:material_ui/material_ui.dart';

class ShopCategoryPillData {
  final String key;
  final String labelKm;
  final String labelEn;
  final Color color;
  final Color tint;

  const ShopCategoryPillData({
    required this.key,
    required this.labelKm,
    required this.labelEn,
    required this.color,
    required this.tint,
  });
}

class ShopLookbookStrip extends StatelessWidget {
  final String selectedCategory;
  final bool onlySale;
  final bool isKm;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback onSelectSale;

  const ShopLookbookStrip({
    super.key,
    required this.selectedCategory,
    required this.onlySale,
    required this.isKm,
    required this.onSelectCategory,
    required this.onSelectSale,
  });

  static const pills = [
    ShopCategoryPillData(
      key: 'All',
      labelKm: 'ទាំងអស់',
      labelEn: 'All',
      color: Color(0xFF2563EB),
      tint: Color(0xFFEFF6FF),
    ),
    ShopCategoryPillData(
      key: '_SALE_',
      labelKm: '🏷️ បញ្ចុះតម្លៃ',
      labelEn: '🏷️ Deals',
      color: Color(0xFFE11D48),
      tint: Color(0xFFFFF1F2),
    ),
    ShopCategoryPillData(
      key: 'Clothing',
      labelKm: 'សម្លៀកបំពាក់',
      labelEn: 'Clothing',
      color: Color(0xFF7C3AED),
      tint: Color(0xFFF5F3FF),
    ),
    ShopCategoryPillData(
      key: 'Bags',
      labelKm: 'កាតាប & កាបូប',
      labelEn: 'Bags',
      color: Color(0xFF0D9488),
      tint: Color(0xFFF0FDFA),
    ),
    ShopCategoryPillData(
      key: 'Shoes',
      labelKm: 'ស្បែកជើង',
      labelEn: 'Shoes',
      color: Color(0xFFEA580C),
      tint: Color(0xFFFFF7ED),
    ),
    ShopCategoryPillData(
      key: 'Accessories',
      labelKm: 'គ្រឿងតុបតែង',
      labelEn: 'Accessories',
      color: Color(0xFF059669),
      tint: Color(0xFFECFDF5),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < pills.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _CategoryPill(
                  data: pills[i],
                  isKm: isKm,
                  selected: pills[i].key == '_SALE_'
                      ? onlySale
                      : (!onlySale && selectedCategory == pills[i].key),
                  onTap: () {
                    if (pills[i].key == '_SALE_') {
                      onSelectSale();
                    } else {
                      onSelectCategory(pills[i].key);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 102,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _LookbookCard(
                colors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                badge: 'STREETWEAR',
                badgeBg: Colors.white.withValues(alpha: 0.22),
                badgeFg: Colors.white,
                title: isKm ? 'ឈុតអាវ & ខោជើងធំ' : 'Tees & Wide-Leg Fits',
                subtitle: isKm
                    ? 'ចាប់ពី \$2.50 • 8 ម៉ូដ'
                    : 'From \$2.50 • 8 styles',
                onTap: () => onSelectCategory('Clothing'),
              ),
              const SizedBox(width: 10),
              _LookbookCard(
                colors: const [Color(0xFF0D9488), Color(0xFF059669)],
                badge: 'SAVE -\$5.65',
                badgeBg: const Color(0xFFFACC15),
                badgeFg: const Color(0xFF0F172A),
                title: isKm ? 'កាតាបស្ពាយ & គ្រឿងតុបតែង' : 'Bags & Accessories',
                subtitle: isKm
                    ? 'បញ្ចុះតម្លៃពិសេសប្រចាំថ្ងៃ'
                    : 'Daily special deals',
                onTap: () => onSelectCategory('Bags'),
              ),
              const SizedBox(width: 10),
              _LookbookCard(
                colors: const [Color(0xFFF97316), Color(0xFFE11D48)],
                badge: 'SNEAKER DROP',
                badgeBg: Colors.white,
                badgeFg: const Color(0xFFE11D48),
                title: isKm ? 'ស្បែកជើងម៉ូដថ្មី' : 'Fresh Sneakers',
                subtitle: isKm ? 'រត់ហាត់ប្រាណ & ដើរលេង' : 'Running & Court',
                onTap: () => onSelectCategory('Shoes'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final ShopCategoryPillData data;
  final bool isKm;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.data,
    required this.isKm,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? data.color : data.tint,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? data.color : data.color.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          isKm ? data.labelKm : data.labelEn,
          style: TextStyle(
            color: selected ? Colors.white : data.color,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _LookbookCard extends StatelessWidget {
  final List<Color> colors;
  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LookbookCard({
    required this.colors,
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 214,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: badgeFg,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
