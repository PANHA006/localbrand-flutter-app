import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/providers/app_providers.dart';
import 'package:localbrand/features/cart/cart_screen.dart';
import 'package:localbrand/features/cart/widgets/cart_item_card.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  const sampleProduct = Product(
    id: 101,
    name: 'Short-Sleeve Faux Leather Shirt',
    nameKm: 'អាវយឺតដៃខ្លី',
    category: 'Apparel',
    categoryKm: 'សម្លៀកបំពាក់',
    price: 19.31,
    image: '',
    tag: 'New',
    tagKm: 'ថ្មី',
    color: 'Black',
    colorKm: 'Black',
    stock: 10,
    description: '',
    descriptionKm: '',
  );

  testWidgets('CartScreen renders clean cards, stepper, shipping, and coupon', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(cartProvider.notifier).add(sampleProduct, quantity: 1);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: CartScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CartItemCard), findsOneWidget);
    expect(find.text('សម្លៀកបំពាក់'), findsOneWidget);
    expect(find.text('អាវយឺតដៃខ្លី'), findsOneWidget);
    expect(find.text('\$19.31'), findsWidgets);
    expect(find.text('ទូទាត់ (1)'), findsOneWidget);

    // Tap + circular stepper to increment quantity to 2
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('\$38.62'), findsWidgets);
    expect(find.text('ទូទាត់ (2)'), findsOneWidget);

    // Scroll to coupon card and apply WELCOME10
    await tester.scrollUntilVisible(
      find.text('យល់ព្រម'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'WELCOME10');
    await tester.tap(find.text('យល់ព្រម'));
    await tester.pumpAndSettle();

    expect(find.text('ដកចេញ'), findsOneWidget);

    // Clear voucher, open "មើលទាំងអស់ (5)" sheet and apply NEWUSER5 ($5.00 off)
    await tester.tap(find.text('ដកចេញ'));
    await tester.pumpAndSettle();

    expect(find.text('មើលទាំងអស់ (5)'), findsOneWidget);
    await tester.tap(find.text('មើលទាំងអស់ (5)'));
    await tester.pumpAndSettle();

    expect(find.text('ប័ណ្ណបញ្ចុះតម្លៃដែលមាន (5)'), findsOneWidget);
    expect(find.text('NEWUSER5'), findsOneWidget);
    expect(find.text('FREESHIPPP'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('NEWUSER5'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('NEWUSER5'));
    await tester.pumpAndSettle();

    expect(container.read(cartProvider).appliedVoucher, 'NEWUSER5');
    expect(container.read(cartProvider).discount, 5.0);
  });
}
