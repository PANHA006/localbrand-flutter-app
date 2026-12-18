/// ទម្រង់ទិន្នន័យសម្រាប់ checkout និង KHQR។
/// Field ទាំងអស់យកតាម backend `routes/orders.js` និង `routes/payments.js`។
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// KHQR payload ដែល backend ត្រឡប់មកវិញ។
class KhqrPayload {
  final bool configured;
  final bool autoVerifyEnabled;
  final bool paid;
  final String orderNumber;
  final String? merchantName;
  final String? currency;
  final double? amount;
  final String? amountFormatted;

  /// `data:image/png;base64,...` — បង្ហាញដោយ `Image.memory`។
  final String? qrDataUrl;
  final String? qrString;
  final String? md5;
  final DateTime? expiresAt;
  final String? error;
  final String? message;

  /// Bakong daily quota អស់ → ត្រូវឈប់ poll ហើយប្រាប់អ្នកប្រើឲ្យផ្ញើ slip។
  final bool rateLimited;

  const KhqrPayload({
    required this.configured,
    required this.autoVerifyEnabled,
    required this.paid,
    required this.orderNumber,
    this.merchantName,
    this.currency,
    this.amount,
    this.amountFormatted,
    this.qrDataUrl,
    this.qrString,
    this.md5,
    this.expiresAt,
    this.error,
    this.message,
    this.rateLimited = false,
  });

  bool get hasQr =>
      (qrDataUrl != null && qrDataUrl!.isNotEmpty) ||
      (qrString != null && qrString!.isNotEmpty);

  bool get isExpired {
    final expiry = expiresAt;
    return expiry != null && DateTime.now().isAfter(expiry);
  }

  Duration get timeRemaining {
    final expiry = expiresAt;
    if (expiry == null) return Duration.zero;
    final remaining = expiry.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  factory KhqrPayload.fromMap(Map<String, dynamic> map) {
    return KhqrPayload(
      configured: map['configured'] == true,
      autoVerifyEnabled: map['autoVerifyEnabled'] == true,
      paid: map['paid'] == true,
      orderNumber: (map['orderNumber'] ?? '').toString(),
      merchantName: map['merchantName']?.toString(),
      currency: map['currency']?.toString(),
      amount: (map['amount'] as num?)?.toDouble(),
      amountFormatted: map['amountFormatted']?.toString(),
      qrDataUrl: map['qrDataUrl']?.toString(),
      qrString: map['qrString']?.toString(),
      md5: map['md5']?.toString(),
      expiresAt: DateTime.tryParse(map['expiresAt']?.toString() ?? ''),
      error: map['error']?.toString(),
      message: map['message']?.toString(),
      rateLimited: map['rateLimited'] == true,
    );
  }
}

/// លទ្ធផល `POST /api/orders` — មាន ២ ប្រភេទ៖ COD និង payment session។
class CheckoutResult {
  final bool isPaymentSession;
  final String orderNumber;
  final String status;
  final double total;
  final double totalKhr;
  final KhqrPayload? khqr;
  final Map<String, dynamic> order;

  const CheckoutResult({
    required this.isPaymentSession,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.totalKhr,
    required this.order,
    this.khqr,
  });

  bool get needsPayment => isPaymentSession;

  factory CheckoutResult.fromResponse(Map<String, dynamic> data) {
    final orderRaw = data['order'];
    final order = orderRaw is Map
        ? Map<String, dynamic>.from(orderRaw)
        : <String, dynamic>{};
    final khqrRaw = data['khqr'];

    return CheckoutResult(
      isPaymentSession: data['isPaymentSession'] == true,
      orderNumber: (order['orderNumber'] ?? '').toString(),
      status: (order['status'] ?? '').toString(),
      total: (order['total'] as num?)?.toDouble() ?? 0,
      totalKhr: (order['totalKhr'] as num?)?.toDouble() ?? 0,
      order: order,
      khqr: khqrRaw is Map
          ? KhqrPayload.fromMap(Map<String, dynamic>.from(khqrRaw))
          : null,
    );
  }
}

enum PaymentCheckState {
  /// បង់ប្រាក់រួច ហើយ order ត្រូវបានបង្កើត
  paid,

  /// នៅរង់ចាំ (poll បន្ត)
  pending,

  /// session ផុតកំណត់ ឬលែងមាន
  expired,

  /// Bakong quota អស់ → ត្រូវការ admin បញ្ជាក់ដោយដៃ
  needsManual,

  /// network/DB error → អាចព្យាយាមម្តងទៀត
  error,
}

class PaymentCheckResult {
  final PaymentCheckState state;
  final String orderNumber;
  final String? status;
  final String? message;
  final Map<String, dynamic>? order;

  const PaymentCheckResult({
    required this.state,
    required this.orderNumber,
    this.status,
    this.message,
    this.order,
  });

  bool get isPaid => state == PaymentCheckState.paid;

  /// ឈប់ poll ព្រោះគ្មានប្រយោជន៍ទៀត។
  bool get shouldStopPolling =>
      state == PaymentCheckState.paid ||
      state == PaymentCheckState.expired ||
      state == PaymentCheckState.needsManual;

  factory PaymentCheckResult.fromMap(Map<String, dynamic> data) {
    final paid = data['paid'] == true;
    final orderRaw = data['order'];
    final order = orderRaw is Map ? Map<String, dynamic>.from(orderRaw) : null;

    if (paid) {
      return PaymentCheckResult(
        state: PaymentCheckState.paid,
        orderNumber: (data['orderNumber'] ?? '').toString(),
        status: data['status']?.toString(),
        order: order,
      );
    }

    if (data['rateLimited'] == true) {
      return PaymentCheckResult(
        state: PaymentCheckState.needsManual,
        orderNumber: (data['orderNumber'] ?? '').toString(),
        message:
            data['error']?.toString() ?? data['responseMessage']?.toString(),
      );
    }

    return PaymentCheckResult(
      state: PaymentCheckState.pending,
      orderNumber: (data['orderNumber'] ?? '').toString(),
      message: data['error']?.toString() ?? data['message']?.toString(),
    );
  }
}

/// អាគុយម៉ង់សម្រាប់ផ្លាស់ទៅ `/payment`។
class KhqrPaymentArgs {
  final String orderNumber;
  final double total;
  final double totalKhr;
  final KhqrPayload khqr;

  const KhqrPaymentArgs({
    required this.orderNumber,
    required this.total,
    required this.totalKhr,
    required this.khqr,
  });
}

class ActiveKhqrPaymentNotifier extends Notifier<KhqrPaymentArgs?> {
  @override
  KhqrPaymentArgs? build() {
    ref.keepAlive();
    return null;
  }

  void setArgs(KhqrPaymentArgs args) => state = args;

  void clear() => state = null;
}

final activeKhqrPaymentProvider =
    NotifierProvider<ActiveKhqrPaymentNotifier, KhqrPaymentArgs?>(
      ActiveKhqrPaymentNotifier.new,
    );
