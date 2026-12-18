import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../products/product_model.dart';
import '../../settings/controllers/vouchers_controller.dart';
import '../../settings/data/voucher_models.dart';
import '../../products/product_repository.dart';
import '../data/cart_models.dart';

class CartNotifier extends Notifier<CartState> {
  static const _key = 'localbrand-cart';

  @override
  CartState build() {
    // ពេលកាតាឡុកផ្លាស់ប្តូរ → ធ្វើឲ្យតម្លៃ/stock ក្នុងកាបូបត្រូវនឹង MongoDB
    ref.listen<AsyncValue<Catalog>>(catalogProvider, (_, next) {
      final catalog = next.value;
      if (catalog != null && catalog.products.isNotEmpty) {
        _syncWithCatalog(catalog.products);
      }
    });
    _load();
    return const CartState();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final restored = <CartItem>[];
      for (final entry in list) {
        if (entry is! Map) continue;
        final map = Map<String, dynamic>.from(entry);
        final qty = (map['quantity'] as num?)?.toInt() ?? 0;
        final snapshot = map['product'];
        // ត្រូវការ snapshot ព្រោះ catalog មិនទាន់ load ពេល app បើក
        if (qty <= 0 || snapshot is! Map) continue;
        restored.add(
          CartItem(
            product: Product.fromMap(Map<String, dynamic>.from(snapshot)),
            quantity: qty,
          ),
        );
      }
      state = state.copyWith(items: restored);
    } catch (_) {}
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      state.items
          .map((e) => {'quantity': e.quantity, 'product': e.product.toMap()})
          .toList(),
    );
    await prefs.setString(_key, encoded);
  }

  /// ធ្វើឲ្យកាបូបត្រូវនឹងកាតាឡុកថ្មី៖ លុបទំនិញដែលលែងមាន, កែតម្លៃ/stock,
  /// និងកាត់ចំនួនលើស stock។
  void _syncWithCatalog(List<Product> products) {
    if (state.items.isEmpty) return;
    final byId = {for (final p in products) p.id: p};
    final updated = <CartItem>[];
    var changed = false;

    for (final item in state.items) {
      final fresh = byId[item.product.id];
      if (fresh == null) {
        changed = true; // ទំនិញត្រូវបានលុបចេញពី MongoDB
        continue;
      }
      final qty = fresh.stock > 0 && item.quantity > fresh.stock
          ? fresh.stock
          : item.quantity;
      if (qty != item.quantity ||
          fresh.price != item.product.price ||
          fresh.stock != item.product.stock) {
        changed = true;
      }
      updated.add(CartItem(product: fresh, quantity: qty));
    }

    if (!changed) return;
    state = state.copyWith(items: updated, clearVoucher: updated.isEmpty);
    _save();
  }

  void add(Product product, {int quantity = 1}) {
    final index = state.items.indexWhere((e) => e.product.id == product.id);
    final updated = List<CartItem>.from(state.items);
    if (index >= 0) {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + quantity,
      );
    } else {
      updated.add(CartItem(product: product, quantity: quantity));
    }
    state = state.copyWith(items: updated);
    _save();
  }

  void updateQuantity(int productId, int quantity) {
    if (quantity < 1) return;
    final updated = state.items
        .map(
          (e) => e.product.id == productId ? e.copyWith(quantity: quantity) : e,
        )
        .toList();
    state = state.copyWith(items: updated);
    _save();
  }

  void removeItem(int productId) {
    final updated = state.items
        .where((e) => e.product.id != productId)
        .toList();
    state = state.copyWith(items: updated, clearVoucher: updated.isEmpty);
    _save();
  }

  bool applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return false;
    final vouchers = ref.read(vouchersProvider);
    VoucherModel? matched;
    for (final v in vouchers) {
      if (v.code.toUpperCase() == normalized && v.isUsable) {
        matched = v;
        break;
      }
    }
    if (matched == null) {
      if (normalized == kSupportedCouponCode ||
          normalized == kTestTenCentsCouponCode) {
        state = state.copyWith(appliedVoucher: normalized);
        return true;
      }
      return false;
    }
    if (state.subtotal < matched.minSpendUsd) {
      return false;
    }
    state = state.copyWith(
      appliedVoucher: normalized,
      appliedVoucherModel: matched,
    );
    return true;
  }

  void clearCoupon() {
    state = state.copyWith(clearVoucher: true);
  }

  void clear() {
    state = const CartState();
    _save();
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);
