import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';

class OrderItemModel {
  final String name;
  final String image;
  final int qty;
  final double priceUsd;

  const OrderItemModel({
    required this.name,
    required this.image,
    required this.qty,
    required this.priceUsd,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      name: (json['name'] ?? json['productName'] ?? '').toString(),
      image: (json['image'] ?? json['imageUrl'] ?? '').toString(),
      qty: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : (json['qty'] is num)
          ? (json['qty'] as num).toInt()
          : int.tryParse((json['quantity'] ?? json['qty'] ?? '1').toString()) ??
                1,
      priceUsd: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse((json['price'] ?? '0').toString()) ?? 0,
    );
  }
}

/// Order ពី `GET /api/orders/mine`។
/// Field យកតាម backend `models/Order.js`។
class OrderModel {
  /// `orderNumber` — public id (មិនមែន MongoDB `_id`)។
  final String id;
  final String? userId;
  final String customerName;
  final String phone;
  final String province;
  final String district;
  final String address;
  final String carrier;
  final String paymentMethod;

  /// `Pending` ឬ `Paid` (backend មានតែ ២)។
  final String paymentStatus;

  final double totalUsd;
  final double totalKhr;
  final int itemsCount;

  /// `Processing` · `Confirmed` · `Shipped` · `Delivered` · `Cancelled`
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;
  final int? rating;
  final String reviewComment;

  const OrderModel({
    required this.id,
    this.userId,
    required this.customerName,
    required this.phone,
    required this.province,
    required this.district,
    required this.address,
    required this.carrier,
    required this.paymentMethod,
    this.paymentStatus = 'Pending',
    required this.totalUsd,
    this.totalKhr = 0,
    this.itemsCount = 0,
    this.status = 'Processing',
    required this.createdAt,
    this.items = const [],
    this.rating,
    this.reviewComment = '',
  });

  bool get isPaid => paymentStatus == 'Paid';
  bool get isCancelled => status == 'Cancelled';
  bool get isDelivered => status == 'Delivered';

  OrderModel copyWith({String? status, String? paymentStatus}) => OrderModel(
    id: id,
    userId: userId,
    customerName: customerName,
    phone: phone,
    province: province,
    district: district,
    address: address,
    carrier: carrier,
    paymentMethod: paymentMethod,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    totalUsd: totalUsd,
    totalKhr: totalKhr,
    itemsCount: itemsCount,
    status: status ?? this.status,
    createdAt: createdAt,
    items: items,
    rating: rating,
    reviewComment: reviewComment,
  );

  factory OrderModel.fromMap(Map<String, dynamic> map, String docId) {
    final ts = map['createdAt'];
    final createdAt = ts is String
        ? (DateTime.tryParse(ts) ?? DateTime.now())
        : DateTime.now();

    final items = map['items'];

    return OrderModel(
      id: docId,
      userId: map['userId']?.toString(),
      customerName: (map['customerName'] as String?) ?? '',
      phone:
          (map['customerPhone'] as String?) ?? (map['phone'] as String?) ?? '',
      province:
          (map['selectedProvince'] as String?) ??
          (map['province'] as String?) ??
          '',
      district:
          (map['customerDistrict'] as String?) ??
          (map['district'] as String?) ??
          '',
      address:
          (map['customerAddress'] as String?) ??
          (map['address'] as String?) ??
          '',
      carrier:
          (map['shippingCarrier'] as String?) ??
          (map['carrier'] as String?) ??
          'VET',
      paymentMethod: (map['paymentMethod'] as String?) ?? 'KHQR',
      paymentStatus: (map['paymentStatus'] as String?) ?? 'Pending',
      totalUsd:
          (map['total'] as num?)?.toDouble() ??
          (map['totalUsd'] as num?)?.toDouble() ??
          0.0,
      totalKhr: (map['totalKhr'] as num?)?.toDouble() ?? 0,
      itemsCount: items is List
          ? items.fold<int>(
              0,
              (sum, item) =>
                  sum +
                  (((item is Map ? item['quantity'] : null) as num?)?.toInt() ??
                      0),
            )
          : 0,
      status: (map['status'] as String?) ?? 'Processing',
      createdAt: createdAt,
      items: items is List
          ? items
                .whereType<Map>()
                .map(
                  (e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      rating: (map['rating'] is num) ? (map['rating'] as num).toInt() : null,
      reviewComment: (map['reviewComment'] as String?) ?? '',
    );
  }
}

class OrderRepository {
  final ApiClient apiClient;

  OrderRepository(this.apiClient);

  /// Throw [ApiException] ពេលបរាជ័យ — UI ត្រូវបង្ហាញ 401/503 ពិត
  /// មិនមែនលេប error ហើយបង្ហាញ "គ្មានការកុម្ម៉ង់" ទេ។
  Future<List<OrderModel>> fetchMyOrders() async {
    try {
      final response = await apiClient.get<Map<String, dynamic>>(
        '/orders/mine',
      );
      final data = response.data?['orders'];
      if (data is! List) {
        throw const ApiException('Invalid orders response');
      }
      return data.whereType<Map>().map((item) {
        final map = Map<String, dynamic>.from(item);
        return OrderModel.fromMap(
          map,
          map['orderNumber']?.toString() ?? map['_id']?.toString() ?? '',
        );
      }).toList();
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// ទាញដំបូង បន្ទាប់មករៀងរាល់ ៣០ វិនាទី (រក្សាទិន្នន័យចាស់បើ poll បរាជ័យ)។
  Stream<List<OrderModel>> watchOrders() async* {
    yield await fetchMyOrders();
    await for (final _ in Stream<void>.periodic(const Duration(seconds: 30))) {
      try {
        yield await fetchMyOrders();
      } catch (_) {
        // បន្តបង្ហាញបញ្ជីចាស់
      }
    }
  }

  /// តាមដាន order សាធារណៈ — `GET /api/orders/track/:orderNumber`។
  Future<Map<String, dynamic>> trackOrder(String orderNumber) async {
    try {
      final code = orderNumber
          .trim()
          .replaceFirst(RegExp(r'^#'), '')
          .toUpperCase();
      final response = await apiClient.get<Map<String, dynamic>>(
        '/orders/track/${Uri.encodeComponent(code)}',
      );
      final tracking = response.data?['tracking'];
      if (tracking is! Map) {
        throw const ApiException('Invalid tracking response');
      }
      return Map<String, dynamic>.from(tracking);
    } catch (error) {
      throw apiClient.toException(error);
    }
  }

  /// Admin តែប៉ុណ្ណោះ (backend `requireAdmin`)។
  Future<void> updateOrderStatus(String orderNumber, String status) async {
    await apiClient.patch<Map<String, dynamic>>(
      '/admin/orders/$orderNumber/status',
      data: {'status': status},
    );
  }

  /// Admin តែប៉ុណ្ណោះ។
  Future<void> deleteOrder(String orderNumber) async {
    await apiClient.delete<Map<String, dynamic>>('/admin/orders/$orderNumber');
  }

  Future<void> submitReview(
    String orderNumber, {
    required int rating,
    required String comment,
  }) async {
    await apiClient.post<Map<String, dynamic>>(
      '/orders/${Uri.encodeComponent(orderNumber)}/review',
      data: {'rating': rating, 'comment': comment},
    );
  }
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(apiClientProvider));
});

/// បញ្ជីការកុម្ម៉ង់របស់អ្នកប្រើប្រេីបច្ចុប្បន្ន (ត្រូវការ login)។
final myOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.watch(orderRepositoryProvider).watchOrders();
});
