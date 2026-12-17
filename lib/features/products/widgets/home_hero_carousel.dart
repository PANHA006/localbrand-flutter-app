import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/product_image.dart';

class HomeHeroCarousel extends StatefulWidget {
  final bool isKm;
  final String? featuredImage;
  final VoidCallback onShopTap;
  final VoidCallback onShoesTap;
  final VoidCallback onCopyWelcome10;

  const HomeHeroCarousel({
    super.key,
    required this.isKm,
    this.featuredImage,
    required this.onShopTap,
    required this.onShoesTap,
    required this.onCopyWelcome10,
  });

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  final _pageCtrl = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isKm = widget.isKm;
    final slides = [
      _HeroSlideData(
        colors: const [Color(0xFF2563EB), Color(0xFF7C3AED)],
        badge: isKm ? 'NEW DROP • ឈុតថ្មី' : 'NEW DROP',
        badgeBg: const Color(0xFFFACC15),
        badgeFg: const Color(0xFF0F172A),
        title: 'Streetwear Tees &\nOversized Fits',
        subtitle: isKm
            ? 'បញ្ចុះតម្លៃរហូតដល់ 40% + ដឹកជញ្ជូនឥតគិតថ្លៃ'
            : 'Up to 40% off + Free Delivery',
        ctaLabel: isKm ? 'ទិញឥឡូវនេះ >' : 'Shop Now >',
        onCta: widget.onShopTap,
        image: widget.featuredImage,
        priceTag: isKm ? 'ចាប់ពី \$2.50' : 'From \$2.50',
      ),
      _HeroSlideData(
        colors: const [Color(0xFFF97316), Color(0xFFE11D48)],
        badge: isKm ? 'SNEAKER FEST • ម៉ូដថ្មី' : 'SNEAKER FEST',
        badgeBg: Colors.white,
        badgeFg: const Color(0xFFE11D48),
        title: isKm
            ? 'ស្បែកជើងម៉ូដថ្មី\n& រត់ហាត់ប្រាណ'
            : 'Fresh Sneakers &\nRunning Kicks',
        subtitle: isKm
            ? 'គុណភាពខ្ពស់ ស្រាលស្រួលពាក់ប្រចាំថ្ងៃ'
            : 'Lightweight comfort for daily wear',
        ctaLabel: isKm ? 'មើលស្បែកជើង >' : 'Explore Shoes >',
        onCta: widget.onShoesTap,
        priceTag: isKm ? 'បញ្ចុះ 40%' : '40% OFF',
      ),
      _HeroSlideData(
        colors: const [Color(0xFF10B981), Color(0xFF0D9488)],
        badge: isKm ? 'ACCESSORIES • WELCOME10' : 'WELCOME10 PROMO',
        badgeBg: const Color(0xFFFEF08A),
        badgeFg: const Color(0xFF064E3B),
        title: isKm
            ? 'គ្រឿងតុបតែង &\nបញ្ចុះតម្លៃ 10%'
            : 'Accessories &\nExtra 10% Off',
        subtitle: isKm
            ? 'ប្រើកូដ WELCOME10 ក្នុងកន្ត្រកទំនិញ'
            : 'Apply code WELCOME10 at checkout',
        ctaLabel: isKm ? 'ចម្លង WELCOME10' : 'Copy WELCOME10',
        onCta: widget.onCopyWelcome10,
        priceTag: 'WELCOME10',
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 196,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _pageIndex = i),
            itemBuilder: (context, index) =>
                _HeroSlideCard(data: slides[index]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final active = i == _pageIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 22 : 7,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFF2563EB)
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(99),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HeroSlideData {
  final List<Color> colors;
  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onCta;
  final String? image;
  final String priceTag;

  const _HeroSlideData({
    required this.colors,
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCta,
    this.image,
    required this.priceTag,
  });
}

class _HeroSlideCard extends StatelessWidget {
  final _HeroSlideData data;

  const _HeroSlideCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: data.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: data.colors.first.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: data.badgeBg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    data.badge,
                    style: TextStyle(
                      color: data.badgeFg,
                      fontWeight: FontWeight.w800,
                      fontSize: 10.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 11.5,
                  ),
                ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: data.colors.first,
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: data.onCta,
                  child: Text(
                    data.ctaLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                width: 102,
                height: 116,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: data.image != null && data.image!.isNotEmpty
                    ? ProductImage(source: data.image!, fit: BoxFit.cover)
                    : const Icon(
                        Icons.local_mall_outlined,
                        color: Colors.white,
                        size: 42,
                      ),
              ),
              Positioned(
                bottom: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    data.priceTag,
                    style: const TextStyle(
                      color: Color(0xFFFACC15),
                      fontWeight: FontWeight.w800,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
