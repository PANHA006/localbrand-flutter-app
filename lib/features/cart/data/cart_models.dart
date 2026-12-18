import '../../../core/constants/cambodia_data.dart';
import '../../products/product_model.dart';
import '../../settings/data/voucher_models.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

class CartState {
  final List<CartItem> items;
  final String? appliedVoucher;
  final VoucherModel? appliedVoucherModel;

  const CartState({
    this.items = const [],
    this.appliedVoucher,
    this.appliedVoucherModel,
  });

  bool get couponApplied => appliedVoucher != null;
  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.product.price * item.quantity);

  /// គណនាបញ្ចុះតម្លៃតាមគូប៉ុងដែលបានអនុវត្ត (គាំទ្រទាំងគូប៉ុងក្នុង My Vouchers)។
  double get discount {
    if (appliedVoucherModel != null) {
      return appliedVoucherModel!.calculateDiscount(subtotal);
    }
    return calculateCouponDiscount(appliedVoucher, subtotal);
  }

  double get afterDiscount => double.parse(
    (subtotal - discount).clamp(0.0, double.infinity).toStringAsFixed(2),
  );

  /// ដឹកជញ្ជូនឥតគិតថ្លៃតាមច្បាប់ backend (`afterDiscount >= 50`) ឬគូប៉ុង Free Shipping។
  bool get qualifiesFreeShipping =>
      appliedVoucher?.trim().toUpperCase() == kTestTenCentsCouponCode ||
      (appliedVoucherModel?.isFreeShipping == true &&
          subtotal >= (appliedVoucherModel?.minSpendUsd ?? 0)) ||
      afterDiscount >= kFreeShippingThreshold;

  /// ចំនួនទៀតដែលត្រូវបន្ថែមដើម្បីបានដឹកជញ្ជូនឥតគិតថ្លៃ។
  double get amountToFreeShipping => (kFreeShippingThreshold - afterDiscount)
      .clamp(0.0, kFreeShippingThreshold);

  /// ថ្លៃដឹកជញ្ជូនតាមច្បាប់ backend។
  double shippingFee({
    required String province,
    required ShippingCarrier carrier,
  }) {
    if (appliedVoucher?.trim().toUpperCase() == kTestTenCentsCouponCode) {
      return 0.0;
    }
    if (appliedVoucherModel?.isFreeShipping == true &&
        subtotal >= (appliedVoucherModel?.minSpendUsd ?? 0)) {
      return 0.0;
    }
    return calculateShippingFee(
      subtotalAfterDiscount: afterDiscount,
      province: province,
      carrier: carrier,
      couponCode: appliedVoucher,
    );
  }

  double totalWith(double shippingFee) => afterDiscount + shippingFee;

  double get productSavings => items.fold(
    0.0,
    (sum, item) =>
        sum +
        ((item.product.oldPrice != null &&
                item.product.oldPrice! > item.product.price)
            ? (item.product.oldPrice! - item.product.price) * item.quantity
            : 0.0),
  );

  double get totalSavings => discount + productSavings;

  CartState copyWith({
    List<CartItem>? items,
    String? appliedVoucher,
    VoucherModel? appliedVoucherModel,
    bool clearVoucher = false,
  }) => CartState(
    items: items ?? this.items,
    appliedVoucher: clearVoucher
        ? null
        : (appliedVoucher ?? this.appliedVoucher),
    appliedVoucherModel: clearVoucher
        ? null
        : (appliedVoucherModel ?? this.appliedVoucherModel),
  );
}
