import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/orders/order_repository.dart';

void main() {
  group('MongoDB API contract models', () {
    test('maps MongoDB product fields including Khmer and stock', () {
      final product = Product.fromMap({
        'id': 15,
        'name': 'Cotton Shirt',
        'nameKm': 'អាវកប្បាស',
        'category': 'Clothing',
        'categoryKm': 'សម្លៀកបំពាក់',
        'price': 12.5,
        'oldPrice': 15,
        'image': 'https://example.com/shirt.jpg',
        'tag': 'New',
        'tagKm': 'ថ្មី',
        'color': 'Black',
        'colorKm': 'ខ្មៅ',
        'stock': 9,
        'description': 'Cotton shirt',
        'descriptionKm': 'អាវកប្បាស',
        '_id': 'mongo-product-id',
      });

      expect(product.id, 15);
      expect(product.docId, isNull);
      expect(product.price, 12.5);
      expect(product.oldPrice, 15);
      expect(product.stock, 9);
      expect(product.localizedName('km'), 'អាវកប្បាស');
    });

    test('maps MongoDB order fields and ISO timestamp', () {
      final order = OrderModel.fromMap({
        'orderNumber': 'VET-KH123456',
        'userId': 'mongo-user-id',
        'customerName': 'Sophea',
        'customerPhone': '012345678',
        'selectedProvince': 'Phnom Penh',
        'customerDistrict': 'Chamkarmon',
        'customerAddress': 'Street 1',
        'shippingCarrier': 'VET',
        'paymentMethod': 'KHQR',
        'total': 12.75,
        'status': 'Confirmed',
        'createdAt': '2026-12-11T09:00:00.000Z',
      }, 'VET-KH123456');

      expect(order.id, 'VET-KH123456');
      expect(order.userId, 'mongo-user-id');
      expect(order.phone, '012345678');
      expect(order.province, 'Phnom Penh');
      expect(order.district, 'Chamkarmon');
      expect(order.carrier, 'VET');
      expect(order.paymentMethod, 'KHQR');
      expect(order.totalUsd, 12.75);
      expect(order.status, 'Confirmed');
      expect(
        order.createdAt.toUtc().toIso8601String(),
        '2026-12-11T09:00:00.000Z',
      );
    });

    test('maps snake and fallback order values safely', () {
      final order = OrderModel.fromMap({
        'customerName': 'Guest',
        'total': 0,
        'status': null,
        'paymentMethod': null,
      }, 'fallback-id');

      expect(order.id, 'fallback-id');
      expect(order.totalUsd, 0);
      expect(order.status, 'Processing');
      expect(order.paymentMethod, 'KHQR');
    });
  });
}
