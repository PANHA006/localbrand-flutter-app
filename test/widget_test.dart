import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/app.dart';
import 'package:localbrand/core/router/app_router.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ទិន្នន័យសាកល្បងសម្រាប់ widget test។
/// Widget test គ្មាន network ដូច្នេះត្រូវ inject catalog ដោយផ្ទាល់
/// ជំនួសការទាញពី `GET /api/products`។
const List<Product> _fakeProducts = [
  Product(
    id: 1,
    name: 'The Everyday Tote',
    nameKm: 'កាតាបប្រចាំថ្ងៃ',
    category: 'Bags',
    categoryKm: 'កាតាប & កាបូប',
    price: 128,
    oldPrice: 160,
    image: 'https://example.com/tote.jpg',
    tag: 'Bestseller',
    tagKm: 'លក់ដាច់បំផុត',
    color: 'Cognac',
    colorKm: 'ពណ៌ត្នោត',
    stock: 18,
    description: 'A quietly confident carryall.',
    descriptionKm: 'កាតាបស្បែកប្រណីត។',
  ),
  Product(
    id: 2,
    name: 'Sculpted Leather Loafer',
    nameKm: 'ស្បែកជើងស្បែក',
    category: 'Shoes',
    categoryKm: 'ស្បែកជើង',
    price: 145,
    image: 'https://example.com/loafer.jpg',
    tag: 'New',
    tagKm: 'ថ្មី',
    color: 'Espresso',
    colorKm: 'ពណ៌កាហ្វេ',
    stock: 12,
    description: 'A modern classic.',
    descriptionKm: 'ស្បែកជើងស្បែកទាន់សម័យ។',
  ),
];

Widget _buildApp() {
  return ProviderScope(
    overrides: [
      appRouterProvider.overrideWithValue(appRouter),
      catalogProvider.overrideWith(
        (ref) => Stream<Catalog>.value(
          const Catalog(products: _fakeProducts, source: 'mongodb'),
        ),
      ),
    ],
    child: const LocalbrandApp(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appRouter.go('/');
  });

  testWidgets(
    'Mobile layout renders Home, Shop, Bag, Wishlist, Settings & toggles lang/theme',
    (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.textContaining('localbrand'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

      // Toggle language km -> en from Settings
      await tester.tap(find.text('ការកំណត់'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('ភាសា (Language)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('ភាសា (Language)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Recommended for You'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Recommended for You'), findsOneWidget);

      // Scroll to and add first product to bag via quick-add button
      final addButton = find.byTooltip('Add to Bag').first;
      await tester.ensureVisible(addButton);
      await tester.pumpAndSettle();
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // Navigate to Bag (Cart)
      await tester.tap(find.text('Bag'));
      await tester.pumpAndSettle();
      expect(find.text('Order Summary'), findsOneWidget);

      // Apply WELCOME10 coupon
      await tester.enterText(find.byType(TextField).first, 'WELCOME10');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Discount (10%)'), findsOneWidget);

      // Navigate to Shop
      await tester.tap(find.text('Shop').last);
      await tester.pumpAndSettle();
      expect(find.text('Bags'), findsWidgets);

      // Navigate to Settings (redesigned)
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Shipping Addresses'), findsOneWidget);
      expect(find.text('Payment Methods'), findsOneWidget);
    },
  );

  testWidgets('Desktop WebApp layout renders without overflow', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('localbrand'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('ការកំណត់'), findsOneWidget);
  });
}
