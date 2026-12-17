import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/cambodia_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../products/product_model.dart';
import '../products/product_repository.dart';
import '../settings/controllers/vouchers_controller.dart';
import 'widgets/cart_coupon_card.dart';
import 'widgets/cart_cross_sell_shelf.dart';
import 'widgets/cart_free_shipping_card.dart';
import 'widgets/cart_item_card.dart';
import 'widgets/cart_sheets.dart';
import 'widgets/cart_summary_card.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon(bool isKm) {
    final code = _couponController.text.trim();
    if (code.isEmpty) return;
    final ok = ref.read(cartProvider.notifier).applyCoupon(code);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (isKm ? 'បានប្រើប្រាស់កូដ $code!' : 'Applied coupon $code!')
              : (isKm
                    ? 'កូដមិនត្រឹមត្រូវ ឬមិនទាន់គ្រប់លក្ខខណ្ឌចំណាយ'
                    : 'Invalid coupon or minimum spend not met'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final isKm = lang == 'km';
    final currencyMode = ref.watch(currencyModeProvider);
    final strings = AppStrings(lang);
    final cartState = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final catalogAsync = ref.watch(catalogProvider);
    final defaultProvince = ref.watch(defaultProvinceProvider);
    final defaultCarrier = ref.watch(defaultCarrierProvider);
    final vouchersState = ref.watch(vouchersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    const blueAccent = Color(0xFF2563EB);

    if (cartState.items.isEmpty) {
      return Container(
        color: pageBg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: blueAccent.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 34,
                        color: blueAccent,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.cartEmpty,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.cartEmptyDesc,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: blueAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => context.go('/shop'),
                      child: Text(strings.browseShop),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final shippingFee = cartState.shippingFee(
      province: defaultProvince,
      carrier: defaultCarrier,
    );
    final grandTotal = cartState.totalWith(shippingFee);

    final inCartIds = cartState.items.map((e) => e.product.id).toSet();
    final catalogProducts = catalogAsync.value?.products ?? const <Product>[];
    final crossSell = catalogProducts
        .where((p) => !inCartIds.contains(p.id))
        .take(6)
        .toList();

    return Container(
      color: pageBg,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CartFreeShippingCard(
                          afterDiscountUsd: cartState.afterDiscount,
                          amountRemainingUsd: cartState.amountToFreeShipping,
                          isKm: isKm,
                          cardBg: cardBg,
                          borderColor: cardBorder,
                        ),
                        const SizedBox(height: 14),
                        for (final item in cartState.items) ...[
                          CartItemCard(
                            item: item,
                            isKm: isKm,
                            currencyMode: currencyMode,
                            cardBg: cardBg,
                            borderColor: cardBorder,
                            onRemove: () =>
                                cartNotifier.removeItem(item.product.id),
                            onDecrement: () => cartNotifier.updateQuantity(
                              item.product.id,
                              item.quantity - 1,
                            ),
                            onIncrement: () => cartNotifier.updateQuantity(
                              item.product.id,
                              item.quantity + 1,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        CartCouponCard(
                          controller: _couponController,
                          appliedVoucher: cartState.appliedVoucher,
                          availableCount: vouchersState
                              .where((v) => v.isUsable)
                              .length,
                          isKm: isKm,
                          cardBg: cardBg,
                          borderColor: cardBorder,
                          onViewAll: () => showCartVouchersSheet(
                            context: context,
                            ref: ref,
                            isKm: isKm,
                            onApplyCode: (code) =>
                                _couponController.text = code,
                          ),
                          onApply: () => _applyCoupon(isKm),
                          onClear: () {
                            _couponController.clear();
                            cartNotifier.clearCoupon();
                          },
                        ),
                        const SizedBox(height: 14),
                        CartSummaryCard(
                          totalCount: cartState.totalCount,
                          subtotalUsd: cartState.subtotal,
                          discountUsd: cartState.discount,
                          appliedVoucher: cartState.appliedVoucher,
                          shippingFeeUsd: shippingFee,
                          grandTotalUsd: grandTotal,
                          currencyMode: currencyMode,
                          isKm: isKm,
                          cardBg: cardBg,
                          borderColor: cardBorder,
                        ),
                        if (crossSell.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          CartCrossSellShelf(
                            products: crossSell,
                            currencyMode: currencyMode,
                            isKm: isKm,
                            cardBg: cardBg,
                            borderColor: cardBorder,
                            onSeeMore: () => context.go('/shop'),
                            onAddProduct: (product) {
                              cartNotifier.add(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isKm
                                        ? 'បានបន្ថែម ${product.nameKm} ចូលកន្ត្រក'
                                        : 'Added ${product.name} to cart',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sticky Checkout Bar
          Container(
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(top: BorderSide(color: cardBorder)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isKm ? 'សរុបត្រូវទូទាត់' : 'Total Payable',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                formatPrice(grandTotal, currencyMode),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              if (cartState.totalSavings > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: blueAccent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Save ${formatPrice(cartState.totalSavings, currencyMode)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: blueAccent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: blueAccent,
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => context.push('/checkout'),
                      child: Text(
                        isKm
                            ? 'ទូទាត់ (${cartState.totalCount})'
                            : 'Checkout (${cartState.totalCount})',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
