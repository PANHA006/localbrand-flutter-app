import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/features/products/home_screen.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:localbrand/features/products/widgets/home_category_strip.dart';
import 'package:localbrand/features/products/widgets/home_flash_deals_shelf.dart';
import 'package:localbrand/features/products/widgets/home_hero_carousel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const sampleProducts = [
    Product(
      id: 1,
      name: 'Short-Sleeve Faux Leather Shirt',
      nameKm: 'អាវដៃខ្លី',
      category: 'Clothing',
      categoryKm: 'សម្លៀកបំពាក់',
      price: 19.31,
      oldPrice: 26.00,
      image: '',
      tag: 'New',
      tagKm: 'ថ្មី',
      color: 'Black',
      colorKm: 'Black',
      stock: 6,
      description: 'Streetwear shirt',
      descriptionKm: 'អាវម៉ូដថ្មី',
    ),
    Product(
      id: 2,
      name: 'Cushioned Mesh Running',
      nameKm: 'ស្បែកជើងរត់',
      category: 'Shoes',
      categoryKm: 'ស្បែកជើង',
      price: 18.00,
      oldPrice: 30.00,
      image: '',
      tag: 'Sale',
      tagKm: 'បញ្ចុះតម្លៃ',
      color: 'Red',
      colorKm: 'Red',
      stock: 3,
      description: 'Running shoe',
      descriptionKm: 'ស្បែកជើងរត់',
    ),
    Product(
      id: 3,
      name: 'Hello Kitty Unisex Cap',
      nameKm: 'មួក',
      category: 'Accessories',
      categoryKm: 'គ្រឿងតុបតែង',
      price: 9.95,
      oldPrice: 14.50,
      image: '',
      tag: '',
      tagKm: '',
      color: 'White',
      colorKm: 'White',
      stock: 4,
      description: 'Cap',
      descriptionKm: 'មួក',
    ),
  ];

  testWidgets(
    'HomeScreen renders carousel, categories, flash deals, mood pills, and size picker',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            catalogProvider.overrideWith(
              (ref) => Stream.value(
                const Catalog(products: sampleProducts, source: 'mongodb'),
              ),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: HomeScreen())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeHeroCarousel), findsOneWidget);
      expect(find.byType(HomeCategoryStrip), findsOneWidget);
      expect(find.byType(HomeFlashDealsShelf), findsOneWidget);
      expect(find.text('បញ្ចុះតម្លៃពិសេស 🔥'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.textContaining('ក្រោម \$15'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('ក្រោម \$15'), findsOneWidget);

      // Tap product in Flash Deals to open Quick View with Size Picker
      await tester.scrollUntilVisible(
        find.text('អាវដៃខ្លី').first,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('អាវដៃខ្លី').first);
      await tester.pumpAndSettle();

      expect(find.text('ជ្រើសរើសទំហំ (Size)'), findsOneWidget);
      expect(find.text('M'), findsOneWidget);
      expect(find.text('XL'), findsOneWidget);
    },
  );
}
