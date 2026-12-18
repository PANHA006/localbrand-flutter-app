import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/constants/cambodia_data.dart';
import 'package:localbrand/core/providers/app_providers.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product _product({
  int id = 15,
  double price = 10,
  int stock = 20,
  String name = 'Cotton Shirt',
}) {
  return Product(
    id: id,
    name: name,
    nameKm: 'អាវកប្បាស',
    category: 'Clothing',
    categoryKm: 'សម្លៀកបំពាក់',
    price: price,
    image: 'https://example.com/shirt.jpg',
    tag: 'New',
    tagKm: 'ថ្មី',
    color: 'Black',
    colorKm: 'ខ្មៅ',
    stock: stock,
    description: 'Cotton shirt',
    descriptionKm: 'អាវកប្បាស',
  );
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 80));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'restores cart from stored product snapshot (not sample catalog)',
    () async {
      SharedPreferences.setMockInitialValues({
        'localbrand-cart': jsonEncode([
          {
            'quantity': 2,
            'product': {
              'id': 15,
              'name': 'Cotton Shirt',
              'nameKm': 'អាវកប្បាស',
              'category': 'Clothing',
              'categoryKm': 'សម្លៀកបំពាក់',
              'price': 12.5,
              'image': 'https://example.com/shirt.jpg',
              'tag': 'New',
              'tagKm': 'ថ្មី',
              'color': 'Black',
              'colorKm': 'ខ្មៅ',
              'stock': 9,
              'description': 'Cotton shirt',
              'descriptionKm': 'អាវកប្បាស',
            },
          },
        ]),
      });

      final container = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith((ref) => const Stream<Catalog>.empty()),
        ],
      );
      addTearDown(container.dispose);

      // ត្រូវការ listener ដើម្បីរក្សា provider ឲ្យរស់ (Riverpod 3 auto-dispose)
      container.listen(cartProvider, (_, _) {});
      await _settle();

      final cart = container.read(cartProvider);
      expect(cart.items, hasLength(1));
      expect(cart.items.first.product.id, 15);
      expect(cart.items.first.quantity, 2);
      expect(cart.subtotal, 25.0);
    },
  );

  test('ignores legacy cart entries that only stored an id', () async {
    SharedPreferences.setMockInitialValues({
      'localbrand-cart': jsonEncode([
        {'id': 1, 'quantity': 3},
      ]),
    });

    final container = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) => const Stream<Catalog>.empty()),
      ],
    );
    addTearDown(container.dispose);

    container.listen(cartProvider, (_, _) {});
    await _settle();

    expect(container.read(cartProvider).items, isEmpty);
  });

  test('syncs price, stock and quantity when the catalog refreshes', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = StreamController<Catalog>.broadcast();

    final container = ProviderContainer(
      overrides: [catalogProvider.overrideWith((ref) => controller.stream)],
    );
    addTearDown(() {
      container.dispose();
      unawaited(controller.close());
    });

    container.listen(catalogProvider, (_, _) {});
    container.listen(cartProvider, (_, _) {});
    await _settle();

    container
        .read(cartProvider.notifier)
        .add(_product(price: 10, stock: 20), quantity: 12);
    await _settle();
    expect(container.read(cartProvider).items.first.quantity, 12);

    // MongoDB ឥឡូវ: តម្លៃ 12.5, stock នៅសល់ 9
    controller.add(
      Catalog(products: [_product(price: 12.5, stock: 9)], source: 'mongodb'),
    );
    await _settle();

    final cart = container.read(cartProvider);
    expect(cart.items.first.product.price, 12.5);
    expect(cart.items.first.product.stock, 9);
    expect(
      cart.items.first.quantity,
      9,
      reason: 'ត្រូវកាត់ចំនួនមិនឲ្យលើស stock',
    );
    expect(cart.subtotal, 112.5);
  });

  test('drops cart items that no longer exist in MongoDB', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = StreamController<Catalog>.broadcast();

    final container = ProviderContainer(
      overrides: [catalogProvider.overrideWith((ref) => controller.stream)],
    );
    addTearDown(() {
      container.dispose();
      unawaited(controller.close());
    });

    container.listen(catalogProvider, (_, _) {});
    container.listen(cartProvider, (_, _) {});
    await _settle();

    container.read(cartProvider.notifier).add(_product(id: 15), quantity: 1);
    container
        .read(cartProvider.notifier)
        .add(_product(id: 99, name: 'Gone'), quantity: 1);
    await _settle();
    expect(container.read(cartProvider).items, hasLength(2));

    controller.add(Catalog(products: [_product(id: 15)], source: 'mongodb'));
    await _settle();

    final cart = container.read(cartProvider);
    expect(cart.items, hasLength(1));
    expect(cart.items.first.product.id, 15);
  });

  group('CartState pricing matches backend', () {
    test('WELCOME10 gives exactly 10% off', () {
      const state = CartState(items: [], appliedVoucher: kSupportedCouponCode);

      // subtotal 0 → no discount; ប្រើ getter ផ្ទាល់សម្រាប់ការគណនា
      expect(state.discount, 0);

      final cart = CartState(
        items: [CartItem(product: _product(price: 100), quantity: 1)],
        appliedVoucher: kSupportedCouponCode,
      );

      expect(cart.subtotal, 100);
      expect(cart.discount, 10.0);
      expect(cart.afterDiscount, 90.0);
    });

    test('shipping and total follow backend rules', () {
      final small = CartState(
        items: [CartItem(product: _product(price: 10), quantity: 1)],
      );

      // ខេត្ត + តម្លៃក្រោម 50 → គិតថ្លៃ
      expect(
        small.shippingFee(
          province: 'Siem Reap (ខេត្តសៀមរាប)',
          carrier: ShippingCarrier.vet,
        ),
        kVetShippingFee,
      );
      expect(
        small.totalWith(
          small.shippingFee(
            province: 'Siem Reap (ខេត្តសៀមរាប)',
            carrier: ShippingCarrier.jnt,
          ),
        ),
        12.5,
      );

      // ភ្នំពេញ → ឥតគិតថ្លៃ
      expect(
        small.shippingFee(
          province: 'Phnom Penh (រាជធានីភ្នំពេញ)',
          carrier: ShippingCarrier.jnt,
        ),
        0.0,
      );

      // ≥ $50 → ឥតគិតថ្លៃ
      final large = CartState(
        items: [CartItem(product: _product(price: 60), quantity: 1)],
      );
      expect(
        large.shippingFee(
          province: 'Siem Reap (ខេត្តសៀមរាប)',
          carrier: ShippingCarrier.vet,
        ),
        0.0,
      );
      expect(large.qualifiesFreeShipping, isTrue);
    });

    test('amountToFreeShipping uses after-discount subtotal', () {
      final cart = CartState(
        items: [CartItem(product: _product(price: 100), quantity: 1)],
        appliedVoucher: kSupportedCouponCode,
      );

      // 100 - 10 = 90 → លើស 50 រួចហើយ
      expect(cart.amountToFreeShipping, 0.0);

      final small = CartState(
        items: [CartItem(product: _product(price: 20), quantity: 1)],
      );
      expect(small.amountToFreeShipping, 30.0);
    });

    test('applyCoupon rejects codes the backend does not support', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith((ref) => const Stream<Catalog>.empty()),
        ],
      );
      addTearDown(container.dispose);
      container.listen(cartProvider, (_, _) {});
      await _settle();

      final notifier = container.read(cartProvider.notifier);
      notifier.add(_product(price: 20), quantity: 1);

      expect(notifier.applyCoupon('BLUE15'), isFalse);
      expect(notifier.applyCoupon('SAVE25'), isFalse);
      expect(notifier.applyCoupon('FREESHIP'), isFalse);
      expect(container.read(cartProvider).appliedVoucher, isNull);

      expect(notifier.applyCoupon('welcome10'), isTrue);
      expect(container.read(cartProvider).appliedVoucher, 'WELCOME10');
    });

    test(
      'TEST010 discounts total price (including shipping) to \$0.10',
      () async {
        SharedPreferences.setMockInitialValues({});
        final container = ProviderContainer(
          overrides: [
            catalogProvider.overrideWith(
              (ref) => const Stream<Catalog>.empty(),
            ),
          ],
        );
        addTearDown(container.dispose);
        container.listen(cartProvider, (_, _) {});
        await _settle();

        final notifier = container.read(cartProvider.notifier);
        notifier.add(_product(price: 25.50), quantity: 2); // subtotal = 51.00

        expect(notifier.applyCoupon('test010'), isTrue);
        final cart = container.read(cartProvider);
        expect(cart.appliedVoucher, 'TEST010');
        expect(cart.discount, 50.90);
        expect(cart.afterDiscount, 0.10);
        final fee = cart.shippingFee(
          province: 'Siem Reap (ខេត្តសៀមរាប)',
          carrier: ShippingCarrier.jnt,
        );
        expect(fee, 0.0);
        expect(cart.totalWith(fee), 0.10);
      },
    );
  });
}
