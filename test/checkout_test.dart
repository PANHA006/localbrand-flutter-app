import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localbrand/core/api/api_client.dart';
import 'package:localbrand/core/auth/token_storage.dart';
import 'package:localbrand/features/checkout/checkout_service.dart';
import 'package:localbrand/features/checkout/payment_models.dart';
import 'package:localbrand/features/orders/pending_payment_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

ResponseBody _json(Map<String, dynamic> body, int status) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

({CheckoutService service, _FakeAdapter adapter}) _build(
  Future<ResponseBody> Function(RequestOptions) handler,
) {
  final adapter = _FakeAdapter(handler);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..httpClientAdapter = adapter;
  final client = ApiClient(dio: dio, tokenStorage: _FakeTokenStorage());
  return (service: CheckoutService(client), adapter: adapter);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CheckoutResult', () {
    test('parses COD response without payment session', () {
      final result = CheckoutResult.fromResponse({
        'order': {
          'orderNumber': 'VET-KH123456',
          'status': 'Processing',
          'paymentStatus': 'Pending',
          'total': 14.5,
          'totalKhr': 59450,
        },
      });

      expect(result.isPaymentSession, isFalse);
      expect(result.needsPayment, isFalse);
      expect(result.orderNumber, 'VET-KH123456');
      expect(result.total, 14.5);
      expect(result.totalKhr, 59450);
      expect(result.khqr, isNull);
    });

    test('parses KHQR response with payment session and QR', () {
      final result = CheckoutResult.fromResponse({
        'isPaymentSession': true,
        'order': {
          'orderNumber': 'VET-KH999999',
          'status': 'Pending Payment',
          'paymentStatus': 'Pending',
          'total': 25,
          'totalKhr': 102500,
        },
        'khqr': {
          'configured': true,
          'autoVerifyEnabled': true,
          'paid': false,
          'orderNumber': 'VET-KH999999',
          'merchantName': 'LOCALBRAND SHOP',
          'currency': 'USD',
          'amount': 25,
          'amountFormatted': '\$25.00',
          'qrDataUrl': 'data:image/png;base64,AAAA',
          'expiresAt': '2026-12-11T13:00:00.000Z',
        },
      });

      expect(result.isPaymentSession, isTrue);
      expect(result.needsPayment, isTrue);
      expect(result.khqr, isNotNull);
      expect(result.khqr!.hasQr, isTrue);
      expect(result.khqr!.autoVerifyEnabled, isTrue);
      expect(result.khqr!.amountFormatted, '\$25.00');
      expect(result.khqr!.merchantName, 'LOCALBRAND SHOP');
    });
  });

  group('PaymentCheckResult', () {
    test('maps paid response with promoted order', () {
      final result = PaymentCheckResult.fromMap({
        'paid': true,
        'paymentStatus': 'Paid',
        'status': 'Confirmed',
        'orderNumber': 'VET-KH999999',
        'order': {'orderNumber': 'VET-KH999999', 'total': 25},
      });

      expect(result.isPaid, isTrue);
      expect(result.shouldStopPolling, isTrue);
      expect(result.status, 'Confirmed');
      expect(result.order?['total'], 25);
    });

    test('maps pending response and keeps polling', () {
      final result = PaymentCheckResult.fromMap({
        'paid': false,
        'paymentStatus': 'Pending',
        'autoVerifyEnabled': true,
        'responseMessage': 'Waiting for payment',
      });

      expect(result.state, PaymentCheckState.pending);
      expect(result.shouldStopPolling, isFalse);
    });

    test('stops polling when Bakong quota is exhausted', () {
      final result = PaymentCheckResult.fromMap({
        'paid': false,
        'paymentStatus': 'Pending',
        'rateLimited': true,
        'error': 'Bakong Open API daily check limit reached.',
      });

      expect(result.state, PaymentCheckState.needsManual);
      expect(result.shouldStopPolling, isTrue);
      expect(result.message, contains('limit'));
    });
  });

  group('KhqrPayload', () {
    test('reports expiry and remaining time', () {
      final future = KhqrPayload.fromMap({
        'configured': true,
        'expiresAt': DateTime.now()
            .add(const Duration(minutes: 5))
            .toIso8601String(),
      });
      expect(future.isExpired, isFalse);
      expect(future.timeRemaining.inMinutes, greaterThanOrEqualTo(4));

      final past = KhqrPayload.fromMap({
        'configured': true,
        'expiresAt': DateTime.now()
            .subtract(const Duration(minutes: 1))
            .toIso8601String(),
      });
      expect(past.isExpired, isTrue);
      expect(past.timeRemaining, Duration.zero);
    });
  });

  group('CheckoutService.createOrder', () {
    test('sends backend-compatible payload including JND carrier', () async {
      late RequestOptions captured;
      final ctx = _build((options) async {
        captured = options;
        return _json({
          'order': {
            'orderNumber': 'JT-KH111222',
            'status': 'Processing',
            'total': 12,
            'totalKhr': 49200,
          },
        }, 201);
      });

      final result = await ctx.service.createOrder({
        'items': [
          {'id': 15, 'quantity': 2, 'selectedSize': ''},
        ],
        'couponCode': 'WELCOME10',
        'shippingCarrier': 'JND',
        'paymentMethod': 'COD',
        'customerName': 'Sophea',
        'customerPhone': '012345678',
        'selectedProvince': 'Phnom Penh (រាជធានីភ្នំពេញ)',
        'customerDistrict': 'Chamkarmon',
        'customerAddress': 'St. 271',
        'customerNote': '',
      });

      expect(captured.path, '/orders');
      expect(captured.data['shippingCarrier'], 'JND');
      expect(captured.data['paymentMethod'], 'COD');
      expect(captured.data['items'][0]['id'], 15);
      expect(result.orderNumber, 'JT-KH111222');
    });
  });

  group('CheckoutService.checkPayment', () {
    test('maps 404 to expired so the UI can stop polling', () async {
      final ctx = _build(
        (options) async =>
            _json({'error': 'Payment session #X not found or expired'}, 404),
      );

      final result = await ctx.service.checkPayment('VET-KH999999');

      expect(result.state, PaymentCheckState.expired);
      expect(result.shouldStopPolling, isTrue);
    });

    test('returns error state on network failure without throwing', () async {
      final ctx = _build(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await ctx.service.checkPayment('VET-KH999999');

      expect(result.state, PaymentCheckState.error);
      expect(result.shouldStopPolling, isFalse);
    });
  });

  group('CheckoutService.cancelPayment', () {
    test('treats 404 as already cancelled', () async {
      final ctx = _build(
        (options) async => _json({'error': 'Pending order #X not found'}, 404),
      );

      await expectLater(ctx.service.cancelPayment('VET-KH999999'), completes);
    });

    test('posts orderNumber to /payments/khqr/cancel', () async {
      late RequestOptions captured;
      final ctx = _build((options) async {
        captured = options;
        return _json({'cancelled': true, 'orderNumber': 'VET-KH999999'}, 200);
      });

      await ctx.service.cancelPayment('VET-KH999999');

      expect(captured.path, '/payments/khqr/cancel');
      expect(captured.data['orderNumber'], 'VET-KH999999');
    });
  });

  group('PendingPayment store', () {
    test('persists and removes pending sessions', () async {
      SharedPreferences.setMockInitialValues({});

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(pendingPaymentProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 40));

      final notifier = container.read(pendingPaymentProvider.notifier);
      notifier.add(
        PendingPayment(
          orderNumber: 'VET-KH1',
          total: 10,
          totalKhr: 41000,
          createdAt: DateTime.now(),
          expiresAt: DateTime.now().add(const Duration(minutes: 5)),
        ),
      );

      expect(container.read(pendingPaymentProvider), hasLength(1));

      // បន្ថែមស្ទួនត្រូវជំនួស មិនបង្កើត ២
      notifier.add(
        PendingPayment(
          orderNumber: 'VET-KH1',
          total: 10,
          totalKhr: 41000,
          createdAt: DateTime.now(),
        ),
      );
      expect(container.read(pendingPaymentProvider), hasLength(1));

      notifier.remove('VET-KH1');
      expect(container.read(pendingPaymentProvider), isEmpty);
    });

    test('restores pending sessions from storage', () async {
      SharedPreferences.setMockInitialValues({
        'localbrand_pending_payments': jsonEncode([
          {
            'orderNumber': 'VET-KH555',
            'total': 20,
            'totalKhr': 82000,
            'createdAt': DateTime.now().toIso8601String(),
          },
        ]),
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(pendingPaymentProvider, (_, _) {});
      await Future<void>.delayed(const Duration(milliseconds: 40));

      final pending = container.read(pendingPaymentProvider);
      expect(pending, hasLength(1));
      expect(pending.first.orderNumber, 'VET-KH555');
      expect(pending.first.total, 20);
    });
  });
}
