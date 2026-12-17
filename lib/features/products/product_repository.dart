import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'product_model.dart';

/// លទ្ធផលកាតាឡុកពី `GET /api/products`។
class Catalog {
  final List<Product> products;

  /// `mongodb` = ទិន្នន័យពិតពី MongoDB
  /// `fallback` = backend ផ្ញើ `defaultProducts` មក ព្រោះ DB ដាច់
  final String source;

  const Catalog({required this.products, required this.source});

  static const Catalog empty = Catalog(products: [], source: 'mongodb');

  bool get isFallback => source == 'fallback';
  bool get isEmpty => products.isEmpty;
}

class ProductRepository {
  final ApiClient apiClient;

  ProductRepository(this.apiClient);

  Future<Catalog> fetchCatalog() async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>('/products');
      final data = response.data;
      final raw = data?['products'];

      if (raw is! List) {
        throw const ApiException('Invalid products response');
      }

      final products = raw
          .whereType<Map>()
          .map((item) => Product.fromMap(Map<String, dynamic>.from(item)))
          .toList();

      return Catalog(
        products: products,
        source: (data?['source'] ?? 'mongodb').toString(),
      );
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// ទាញដំបូង បន្ទាប់មករៀងរាល់ ៣០ វិនាទី។
  /// បើ poll បរាជ័យ រក្សាទិន្នន័យចាស់ (មិនបង្ហាញ error លើអ្វីដែលកំពុងឃើញ)។
  Stream<Catalog> watchCatalog() async* {
    yield await fetchCatalog();
    await for (final _ in Stream<void>.periodic(const Duration(seconds: 30))) {
      try {
        yield await fetchCatalog();
      } catch (_) {
        // បន្តបង្ហាញទិន្នន័យចាស់
      }
    }
  }

  Future<Product> createProduct(Product product) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/products',
      data: product.toMap(),
    );
    final data = response.data?['product'];
    if (data is! Map) {
      throw const ApiException('Invalid product response');
    }
    return Product.fromMap(Map<String, dynamic>.from(data));
  }

  Future<Product> updateProduct(Product product) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/products/${product.id}',
      data: product.toMap(),
    );
    final data = response.data?['product'];
    if (data is! Map) {
      throw const ApiException('Invalid product response');
    }
    return Product.fromMap(Map<String, dynamic>.from(data));
  }

  Future<void> deleteProduct(int id) async {
    await apiClient.delete<Map<String, dynamic>>('/products/$id');
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.watch(apiClientProvider));
});

/// កាតាឡុករួម — ប្រើដោយ home, shop, cart, wishlist និង admin។
final catalogProvider = StreamProvider<Catalog>((ref) {
  return ref.watch(productRepositoryProvider).watchCatalog();
});
