import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/api/api_exception.dart';
import 'package:localbrand/core/auth/token_storage.dart';
import 'package:localbrand/features/orders/order_repository.dart';

class _FakeTokenStorage extends TokenStorage {
  String? _token;

  @override
  Future<String?> readAccessToken() async => _token;

  @override
  Future<void> writeAccessToken(String token) async => _token = token;

  @override
  Future<Map<String, dynamic>?> readUserProfile() async => null;

  @override
  Future<void> writeUserProfile(Map<String, dynamic> profile) async {}

  @override
  Future<void> clear() async => _token = null;
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

OrderRepository _repository(
  Future<ResponseBody> Function(RequestOptions) handler,
) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..httpClientAdapter = _FakeAdapter(handler);
  return OrderRepository(
    ApiClient(dio: dio, tokenStorage: _FakeTokenStorage()),
  );
}

void main() {
  group('OrderModel.fromMap', () {
    test('maps backend order fields to Flutter names', () {
      final order = OrderModel.fromMap({
        'orderNumber': 'VET-KH123456',
        'customerName': 'Sophea',
        'customerPhone': '012345678',
        'selectedProvince': 'Phnom Penh (រាជធានីភ្នំពេញ)',
        'customerDistrict': 'Chamkarmon',
        'customerAddress': 'St. 271',
        'shippingCarrier': 'JND',
        'paymentMethod': 'KHQR',
        'paymentStatus': 'Paid',
        'total': 25.5,
        'totalKhr': 104550,
        'status': 'Confirmed',
        'items': [
          {'productId': 15, 'quantity': 2},
          {'productId': 16, 'quantity': 1},
        ],
        'createdAt': '2026-12-11T12:00:00.000Z',
      }, 'VET-KH123456');

      expect(order.id, 'VET-KH123456');
      expect(order.phone, '012345678');
      expect(order.province, contains('Phnom Penh'));
      expect(order.district, 'Chamkarmon');
      expect(order.carrier, 'JND');
      expect(order.paymentStatus, 'Paid');
      expect(order.isPaid, isTrue);
      expect(order.totalUsd, 25.5);
      expect(order.totalKhr, 104550);
      expect(order.itemsCount, 3);
      expect(order.status, 'Confirmed');
      expect(order.createdAt.toUtc().year, 2026);
    });

    test('defaults safely when optional fields are missing', () {
      final order = OrderModel.fromMap({'orderNumber': 'JT-KH1'}, 'JT-KH1');

      expect(order.customerName, '');
      expect(order.carrier, 'VET');
      expect(order.paymentStatus, 'Pending');
      expect(order.isPaid, isFalse);
      expect(order.totalUsd, 0);
      expect(order.itemsCount, 0);
      expect(order.status, 'Processing');
    });
  });

  group('OrderRepository.fetchMyOrders', () {
    test('returns parsed orders from /orders/mine', () async {
      final repo = _repository((options) async {
        expect(options.path, '/orders/mine');
        return _json({
          'orders': [
            {
              'orderNumber': 'VET-KH1',
              'customerName': 'A',
              'customerPhone': '011',
              'selectedProvince': 'Kandal (ខេត្តកណ្តាល)',
              'customerDistrict': 'Ta Khmau',
              'customerAddress': 'St. 1',
              'shippingCarrier': 'VET',
              'paymentMethod': 'COD',
              'paymentStatus': 'Pending',
              'total': 12,
              'status': 'Processing',
              'items': [
                {'quantity': 1},
              ],
              'createdAt': '2026-12-11T12:00:00.000Z',
            },
          ],
        }, 200);
      });

      final orders = await repo.fetchMyOrders();

      expect(orders, hasLength(1));
      expect(orders.first.id, 'VET-KH1');
      expect(orders.first.itemsCount, 1);
    });

    test(
      'throws ApiException instead of silently returning empty list',
      () async {
        final repo = _repository(
          (options) async =>
              _json({'error': 'Invalid or expired session token'}, 401),
        );

        expect(
          () => repo.fetchMyOrders(),
          throwsA(
            isA<ApiException>().having(
              (e) => e.isUnauthorized,
              'isUnauthorized',
              isTrue,
            ),
          ),
        );
      },
    );

    test('throws ApiException when database is down', () async {
      final repo = _repository(
        (options) async => _json({'error': 'Database not connected'}, 503),
      );

      expect(
        () => repo.fetchMyOrders(),
        throwsA(
          isA<ApiException>().having((e) => e.isDbDown, 'isDbDown', isTrue),
        ),
      );
    });
  });

  group('OrderRepository.trackOrder', () {
    test('uppercases and strips leading # from the order number', () async {
      late RequestOptions captured;
      final repo = _repository((options) async {
        captured = options;
        return _json({
          'tracking': {
            'orderNumber': 'VET-KH999',
            'status': 'Shipped',
            'paymentStatus': 'Paid',
            'customerPhoneMasked': '012 *** 678',
            'total': 20,
            'itemsCount': 2,
          },
        }, 200);
      });

      final tracking = await repo.trackOrder(' #vet-kh999 ');

      expect(captured.path, contains('VET-KH999'));
      expect(tracking['status'], 'Shipped');
      expect(tracking['customerPhoneMasked'], '012 *** 678');
    });

    test('maps 404 to a not-found ApiException', () async {
      final repo = _repository(
        (options) async => _json({'error': 'Order #X not found'}, 404),
      );

      expect(
        () => repo.trackOrder('VET-KH000'),
        throwsA(
          isA<ApiException>().having((e) => e.isNotFound, 'isNotFound', isTrue),
        ),
      );
    });
  });
}
