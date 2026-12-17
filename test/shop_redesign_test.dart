import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/providers/app_providers.dart';
import 'package:localbrand/core/widgets/product_card.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:localbrand/features/products/shop_screen.dart';
import 'package:localbrand/features/products/widgets/shop_color_filter_bar.dart';
import 'package:localbrand/features/products/widgets/shop_header_controls.dart';
import 'package:localbrand/features/products/widgets/shop_list_card.dart';
import 'package:localbrand/features/products/widgets/shop_lookbook_strip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const sampleProducts = [
    Product(
      id: 1,
      name: 'Graphic Tee',
      nameKm: 'អាវយឺតដៃខ្លី',
      category: 'Clothing',
      categoryKm: 'សម្លៀកបំពាក់',
      price: 2.50,
      image: '',
      tag: 'New',
      tagKm: 'ថ្មី',
      color: 'Purple',
      colorKm: 'Purple',
      stock: 10,
      description: 'Tee',
      descriptionKm: 'អាវ',
    ),
    Product(
      id: 2,
      name: 'Backpack',
      nameKm: 'កាតាបស្ពាយ',
      category: 'Bags',
      categoryKm: 'កាតាប & កាបូប',
      price: 24.35,
      oldPrice: 30.00,
      image: '',
      tag: 'Sale',
      tagKm: 'បញ្ចុះតម្លៃ',
      color: 'Black',
      colorKm: 'Black',
      stock: 5,
      description: 'Bag',
      descriptionKm: 'កាតាប',
    ),
  ];

  testWidgets(
    'ShopScreen renders search+sort, lookbook, colors, red heart, and Grid/List',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith(
            (ref) => Stream.value(
              const Catalog(products: sampleProducts, source: 'mongodb'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: ShopScreen())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ShopHeaderControls), findsOneWidget);
      expect(find.byType(ShopLookbookStrip), findsOneWidget);
      expect(find.byType(ShopColorFilterBar), findsOneWidget);
      expect(find.text('2 មុខ'), findsOneWidget);
      expect(find.byType(ProductCard), findsNWidgets(2));

      // Toggle wishlist on first product -> heart turns red (#EF4444)
      await tester.tap(find.byIcon(Icons.favorite_border).first);
      await tester.pumpAndSettle();
      final redHeart = tester.widget<Icon>(find.byIcon(Icons.favorite).first);
      expect(redHeart.color, const Color(0xFFEF4444));

      // Switch Grid -> List view via shopGridViewProvider (driven by AppShell header)
      container.read(shopGridViewProvider.notifier).toggle();
      await tester.pumpAndSettle();
      expect(find.byType(ShopListCard), findsNWidgets(2));

      // Open Filter & Sort sheet from ពេញនិយម button
      await tester.tap(find.text('ពេញនិយម').first);
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsOneWidget);
      await tester.tap(find.text('អនុវត្ត'));
      await tester.pumpAndSettle();
    },
  );
}
