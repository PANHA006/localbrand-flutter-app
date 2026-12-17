import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Payment session ដែលបានបង្កើត តែមិនទាន់បង់ប្រាក់។
///
/// ហេតុផលត្រូវរក្សាទុកនៅ client៖ backend លាក់ unpaid KHQR sessions ចេញពី
/// `GET /api/orders/mine` (ត្រឡប់តែ COD ឬ Paid)។ បើមិនរក្សាទុក អ្នកប្រើនឹង
/// បាត់ order របស់ខ្លួន ហើយបង្កើតថ្មីម្តងទៀត (ធ្វើឲ្យមាន session ស្ទួន)។
class PendingPayment {
  final String orderNumber;
  final double total;
  final double totalKhr;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const PendingPayment({
    required this.orderNumber,
    required this.total,
    required this.totalKhr,
    required this.createdAt,
    this.expiresAt,
  });

  bool get isExpired {
    final expiry = expiresAt;
    return expiry != null && DateTime.now().isAfter(expiry);
  }

  Map<String, dynamic> toMap() => {
    'orderNumber': orderNumber,
    'total': total,
    'totalKhr': totalKhr,
    'createdAt': createdAt.toIso8601String(),
    'expiresAt': expiresAt?.toIso8601String(),
  };

  factory PendingPayment.fromMap(Map<String, dynamic> map) {
    return PendingPayment(
      orderNumber: (map['orderNumber'] ?? '').toString(),
      total: (map['total'] as num?)?.toDouble() ?? 0,
      totalKhr: (map['totalKhr'] as num?)?.toDouble() ?? 0,
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      expiresAt: DateTime.tryParse(map['expiresAt']?.toString() ?? ''),
    );
  }
}

class PendingPaymentNotifier extends Notifier<List<PendingPayment>> {
  static const _key = 'localbrand_pending_payments';

  @override
  List<PendingPayment> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final restored = list
          .whereType<Map>()
          .map((e) => PendingPayment.fromMap(Map<String, dynamic>.from(e)))
          .where((e) => e.orderNumber.isNotEmpty)
          .toList();
      if (restored.isNotEmpty) state = restored;
    } catch (_) {
      // ទិន្នន័យចាស់ខូច → ចាប់ផ្តើមថ្មី
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(state.map((e) => e.toMap()).toList()),
    );
  }

  void add(PendingPayment payment) {
    final next = [
      payment,
      ...state.where((e) => e.orderNumber != payment.orderNumber),
    ];
    state = next;
    _save();
  }

  void remove(String orderNumber) {
    final next = state.where((e) => e.orderNumber != orderNumber).toList();
    if (next.length == state.length) return;
    state = next;
    _save();
  }

  void clear() {
    state = const [];
    _save();
  }
}

final pendingPaymentProvider =
    NotifierProvider<PendingPaymentNotifier, List<PendingPayment>>(
      PendingPaymentNotifier.new,
    );
