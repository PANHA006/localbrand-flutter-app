import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/app.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/api/api_exception.dart';
import 'package:localbrand/core/router/app_router.dart';
import 'package:localbrand/features/products/product_model.dart';
import 'package:localbrand/features/products/product_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, int status) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ProductRepository _repository(
  Future<ResponseBody> Function(RequestOptions) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..httpClientAdapter = _FakeAdapter(handler);
  return ProductRepository(ApiClient(dio: dio));
}

const List<Product> _fakeProducts = [
  Product(
    id: 15,
    name: 'Cotton Shirt',
    nameKm: 'អាវកប្បាស',
    category: 'Clothing',
    categoryKm: 'សម្លៀកបំពាក់',
    price: 12.5,
    image: 'https://example.com/shirt.jpg',
    tag: 'New',
    tagKm: 'ថ្មី',
    color: 'Black',
    colorKm: 'ខ្មៅ',
    stock: 9,
    description: 'Cotton shirt',
    descriptionKm: 'អាវកប្បាស',
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProductRepository.fetchCatalog', () {
    test('parses products and mongodb source', () async {
      final repo = _repository((options) async {
        expect(options.path, '/products');
        return _json({
          'products': [
            {
              'id': 15,
              'name': 'Cotton Shirt',
              'nameKm': 'អាវកប្បាស',
              'category': 'Clothing',
              'categoryKm': 'សម្លៀកបំពាក់',
              'price': 12.5,
              'image': 'https://example.com/shirt.jpg',
              'stock': 9,
            },
          ],
          'source': 'mongodb',
        }, 200);
      });

      final catalog = await repo.fetchCatalog();

      expect(catalog.products, hasLength(1));
      expect(catalog.products.first.id, 15);
      expect(catalog.source, 'mongodb');
      expect(catalog.isFallback, isFalse);
    });

    test('flags fallback source so UI can warn about sample data', () async {
      final repo = _repository(
        (options) async => _json({
          'products': [
            {'id': 1, 'name': 'Fallback', 'price': 1, 'image': '', 'stock': 1},
          ],
          'source': 'fallback',
        }, 200),
      );

      final catalog = await repo.fetchCatalog();

      expect(catalog.isFallback, isTrue);
      expect(catalog.products, hasLength(1));
    });

    test('throws ApiException when database is unavailable', () async {
      final repo = _repository(
        (options) async => _json({'error': 'Database not connected'}, 503),
      );

      expect(
        () => repo.fetchCatalog(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isDbDown, 'isDbDown', isTrue)
              .having((e) => e.canRetry, 'canRetry', isTrue),
        ),
      );
    });

    test('throws ApiException on invalid payload', () async {
      final repo = _repository(
        (options) async => _json({'products': 'nope'}, 200),
      );

      expect(() => repo.fetchCatalog(), throwsA(isA<ApiException>()));
    });
  });

  group('Catalog', () {
    test('empty constant is not fallback', () {
      expect(Catalog.empty.isEmpty, isTrue);
      expect(Catalog.empty.isFallback, isFalse);
    });
  });

  group('Home screen catalog states', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      appRouter.go('/');
    });

    testWidgets('shows error and retry when the API is unreachable', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(appRouter),
            catalogProvider.overrideWith(
              (ref) => Stream<Catalog>.error(
                const ApiException('offline', isNetworkError: true),
              ),
            ),
          ],
          child: const LocalbrandApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('មិនអាចភ្ជាប់ server'), findsOneWidget);
      expect(find.text('ព្យាយាមម្តងទៀត'), findsOneWidget);
    });

    testWidgets('warns when the backend returns sample data', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(appRouter),
            catalogProvider.overrideWith(
              (ref) => Stream<Catalog>.value(
                const Catalog(products: _fakeProducts, source: 'fallback'),
              ),
            ),
          ],
          child: const LocalbrandApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('ទិន្នន័យសាកល្បង'), findsOneWidget);
    });
  });
}
