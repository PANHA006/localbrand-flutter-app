import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_service.dart';
import '../../core/constants/cambodia_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import '../notifications/controllers/notifications_controller.dart';
import '../notifications/data/notification_models.dart';
import '../orders/order_repository.dart';
import '../orders/pending_payment_store.dart';
import '../settings/controllers/addresses_controller.dart';
import '../settings/controllers/payment_methods_controller.dart';
import '../settings/data/payment_method_models.dart';
import '../settings/data/stored_address.dart';
import 'checkout_service.dart';
import 'payment_models.dart';
import 'widgets/checkout_address_card.dart';
import 'widgets/checkout_carrier_section.dart';
import 'widgets/checkout_payment_section.dart';
import 'widgets/checkout_step_pills.dart';
import 'widgets/checkout_summary_card.dart';
import 'widgets/sign_in_required_view.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _noteCtrl = TextEditingController();

  StoredAddress? _selectedAddress;
  SavedCard? _selectedCard;
  bool _usingSavedCard = false;
  late ShippingCarrier _carrier;
  PaymentMethod _payment = PaymentMethod.khqr;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _carrier = ref.read(defaultCarrierProvider);
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  StoredAddress? _resolveActiveAddress(List<StoredAddress> saved) {
    if (_selectedAddress != null) {
      final match = saved.where((a) => a.id == _selectedAddress!.id);
      if (match.isNotEmpty) return match.first;
    }
    if (saved.isNotEmpty) {
      final defaults = saved.where((a) => a.isDefault);
      return defaults.isNotEmpty ? defaults.first : saved.first;
    }
    final profile = ref.read(customerProfileProvider);
    final user = ref.read(authStateProvider);
    if (profile.name.isNotEmpty && profile.address.isNotEmpty) {
      return StoredAddress(
        id: 'profile',
        label: 'ផ្ទះ (Home)',
        recipientName: profile.name.isNotEmpty
            ? profile.name
            : (user?.displayName ?? ''),
        phone: profile.phone,
        province: ref.read(defaultProvinceProvider),
        district: profile.district,
        commune: '',
        village: '',
        streetAddress: profile.address,
        carrier: _carrier == ShippingCarrier.jnt
            ? 'J&T Express'
            : 'VET Express',
        isDefault: true,
      );
    }
    return null;
  }

  Future<void> _placeOrder(StoredAddress? activeAddress) async {
    if (_submitting) return;
    final isKm = ref.read(langProvider) == 'km';
    if (activeAddress == null) {
      _showError(
        isKm
            ? 'សូមបន្ថែមអាសយដ្ឋានដឹកជញ្ជូនជាមុន'
            : 'Please add a shipping address first',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final cartState = ref.read(cartProvider);
      final districtText = [
        activeAddress.village,
        activeAddress.commune,
        activeAddress.district,
      ].where((s) => s.trim().isNotEmpty).join(', ');

      final payload = <String, dynamic>{
        'items': cartState.items
            .map(
              (item) => {
                'id': item.product.id,
                'quantity': item.quantity,
                'selectedSize': '',
              },
            )
            .toList(),
        'couponCode': cartState.appliedVoucher ?? '',
        // ⚠️ backend ទទួល 'JND' មិនមែន 'JNT'
        'shippingCarrier': _carrier == ShippingCarrier.vet ? 'VET' : 'JND',
        'paymentMethod': (_usingSavedCard ? PaymentMethod.khqr : _payment).name
            .toUpperCase(),
        'customerName': activeAddress.recipientName,
        'customerPhone': activeAddress.phone,
        'selectedProvince': activeAddress.province,
        'customerDistrict': districtText.isNotEmpty
            ? districtText
            : activeAddress.province,
        'customerAddress': activeAddress.streetAddress,
        'customerNote': _noteCtrl.text.trim(),
      };

      final result = await ref
          .read(checkoutServiceProvider)
          .createOrder(payload);
      ref.invalidate(myOrdersProvider);
      if (!mounted) return;

      final existingProfile = ref.read(customerProfileProvider);
      unawaited(
        ref
            .read(customerProfileProvider.notifier)
            .save(
              existingProfile.copyWith(
                name: activeAddress.recipientName,
                phone: activeAddress.phone,
                district: districtText,
                address: activeAddress.streetAddress,
              ),
            ),
      );

      // --- KHQR / ABA / ACLEDA → PaymentSession ---
      if (result.needsPayment) {
        final khqr = result.khqr;
        if (khqr == null) {
          _showError(
            isKm
                ? 'backend មិនត្រឡប់ទិន្នន័យ KHQR មកទេ'
                : 'The backend did not return KHQR data',
          );
          return;
        }

        ref
            .read(pendingPaymentProvider.notifier)
            .add(
              PendingPayment(
                orderNumber: result.orderNumber,
                total: result.total,
                totalKhr: result.totalKhr,
                createdAt: DateTime.now(),
                expiresAt: khqr.expiresAt,
              ),
            );

        unawaited(
          ref
              .read(notificationsProvider.notifier)
              .pushNotification(
                AppNotificationModel(
                  id: 'real_checkout_khqr_${result.orderNumber}',
                  category: NotificationCategory.orders,
                  period: NotificationPeriod.today,
                  badgeKm: 'KHQR',
                  badgeEn: 'KHQR',
                  titleKm: 'បង្កើតការកុម្ម៉ង់ #${result.orderNumber}',
                  titleEn: 'Created Order #${result.orderNumber}',
                  bodyKm:
                      'សូមស្កេន KHQR ដើម្បីទូទាត់ប្រាក់ \$${result.total.toStringAsFixed(2)}។',
                  bodyEn:
                      'Scan KHQR to complete payment of \$${result.total.toStringAsFixed(2)}.',
                  timeLabelKm: 'ទើបតែបង្កើត',
                  timeLabelEn: 'Just now',
                  ctaLabelKm: 'មើលការកុម្ម៉ង់ →',
                  ctaLabelEn: 'View Order →',
                  routeTarget: '/orders',
                  colorHex: 0xFF2563EB,
                ),
              ),
        );

        final paymentArgs = KhqrPaymentArgs(
          orderNumber: result.orderNumber,
          total: result.total,
          totalKhr: result.totalKhr,
          khqr: khqr,
        );
        ref.read(activeKhqrPaymentProvider.notifier).setArgs(paymentArgs);
        context.push('/payment', extra: paymentArgs);
        return;
      }

      // --- COD → Order ពិត ---
      ref.read(cartProvider.notifier).clear();
      unawaited(
        ref
            .read(notificationsProvider.notifier)
            .pushNotification(
              AppNotificationModel(
                id: 'real_checkout_cod_${result.orderNumber}',
                category: NotificationCategory.orders,
                period: NotificationPeriod.today,
                badgeKm: 'បានបញ្ជាក់',
                badgeEn: 'Confirmed',
                titleKm: 'ការកុម្ម៉ង់ #${result.orderNumber} បានជោគជ័យ!',
                titleEn: 'Order #${result.orderNumber} Confirmed!',
                bodyKm:
                    'សរុប \$${result.total.toStringAsFixed(2)} • ${activeAddress.province}',
                bodyEn:
                    'Total \$${result.total.toStringAsFixed(2)} • ${activeAddress.province}',
                timeLabelKm: 'ទើបតែបង្កើត',
                timeLabelEn: 'Just now',
                ctaLabelKm: 'តាមដានការកុម្ម៉ង់ →',
                ctaLabelEn: 'Track Order →',
                routeTarget: '/orders',
                colorHex: 0xFF10B981,
              ),
            ),
      );
      _showCodSuccess(result, activeAddress);
    } catch (error) {
      if (!mounted) return;
      _showError(error is ApiException ? error.message : error.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showCodSuccess(CheckoutResult result, StoredAddress address) {
    final isKm = ref.read(langProvider) == 'km';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isKm ? 'ការកុម្ម៉ង់បានជោគជ័យ!' : 'Order confirmed!'),
        content: Text(
          '#${result.orderNumber}\n${address.recipientName} · ${address.province}\n'
          '${isKm ? 'សរុប' : 'Total'}: ${formatMoney(result.total)}',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/orders');
            },
            child: Text(isKm ? 'មើលការកុម្ម៉ង់' : 'View orders'),
          ),
        ],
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
    final user = ref.watch(authStateProvider);
    final savedAddresses = ref.watch(addressesProvider);
    final paymentState = ref.watch(paymentMethodsProvider);

    if (user == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: SubPageAppBar(
          title: isKm ? 'ការទូទាត់ប្រាក់' : 'Checkout',
          onBack: () => context.canPop() ? context.pop() : context.go('/cart'),
        ),
        body: SignInRequiredView(isKm: isKm),
      );
    }

    if (cartState.items.isEmpty) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: SubPageAppBar(
          title: isKm ? 'ការទូទាត់ប្រាក់' : 'Checkout',
          onBack: () => context.canPop() ? context.pop() : context.go('/cart'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.shopping_cart_outlined, size: 64),
                const SizedBox(height: 16),
                Text(
                  strings.cartEmpty,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.go('/shop'),
                  child: Text(strings.browseShop),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final activeAddress = _resolveActiveAddress(savedAddresses);
    final activeCard =
        _selectedCard != null &&
            paymentState.cards.any((c) => c.id == _selectedCard!.id)
        ? paymentState.cards.firstWhere((c) => c.id == _selectedCard!.id)
        : paymentState.defaultCard;
    final activeProvince = activeAddress != null
        ? activeAddress.province
        : ref.read(defaultProvinceProvider);
    final shippingFee = calculateShippingFee(
      subtotalAfterDiscount: cartState.afterDiscount,
      province: activeProvince,
      carrier: _carrier,
      couponCode: cartState.appliedVoucher,
    );
    final grandTotal = cartState.afterDiscount + shippingFee;
    final carrierLabel = _carrier == ShippingCarrier.vet
        ? 'VET Express'
        : 'J&T Express';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: SubPageAppBar(
        title: isKm ? 'ការទូទាត់ប្រាក់' : 'Checkout',
        onBack: () => context.canPop() ? context.pop() : context.go('/cart'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(
              Icons.verified_user_outlined,
              color: Color(0xFF2563EB),
              size: 20,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          CheckoutStepPillsBar(isKm: isKm),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckoutSectionTitle(
                        step: '01',
                        title: isKm
                            ? 'ព័ត៌មានដឹកជញ្ជូន'
                            : 'Shipping Information',
                        trailing: savedAddresses.isNotEmpty
                            ? TextButton(
                                onPressed: () => showSavedAddressPickerSheet(
                                  context: context,
                                  addresses: savedAddresses,
                                  selectedId: activeAddress?.id,
                                  isKm: isKm,
                                  onSelected: (addr) =>
                                      setState(() => _selectedAddress = addr),
                                  onManageAddresses: () =>
                                      context.push('/addresses'),
                                ),
                                child: Text(
                                  isKm ? 'ផ្លាស់ប្តូរ >' : 'Change >',
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 8),
                      CheckoutAddressCard(
                        address: activeAddress,
                        isKm: isKm,
                        noteController: _noteCtrl,
                        onChangeAddress: () => showSavedAddressPickerSheet(
                          context: context,
                          addresses: savedAddresses,
                          selectedId: activeAddress?.id,
                          isKm: isKm,
                          onSelected: (addr) =>
                              setState(() => _selectedAddress = addr),
                          onManageAddresses: () => context.push('/addresses'),
                        ),
                        onAddAddress: () => context.push('/addresses'),
                      ),
                      const SizedBox(height: 20),
                      CheckoutSectionTitle(
                        step: '02',
                        title: isKm ? 'ក្រុមហ៊ុនដឹកជញ្ជូន' : 'Delivery Carrier',
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: shippingFee == 0
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            shippingFee == 0
                                ? (isKm ? 'ឥតគិតថ្លៃ' : 'Free')
                                : formatPrice(shippingFee, currencyMode),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: shippingFee == 0
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      CheckoutCarrierSection(
                        selected: _carrier,
                        isKm: isKm,
                        onChanged: (c) => setState(() => _carrier = c),
                      ),
                      const SizedBox(height: 20),
                      CheckoutSectionTitle(
                        step: '03',
                        title: isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Method',
                        trailing: Text(
                          _usingSavedCard && activeCard != null
                              ? '${activeCard.network.label} •••• ${activeCard.last4}'
                              : _payment.name.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      CheckoutPaymentSection(
                        selected: _payment,
                        usingSavedCard: _usingSavedCard,
                        savedCards: paymentState.cards,
                        selectedCard: activeCard,
                        isKm: isKm,
                        onSelectMethod: (p) => setState(() {
                          _payment = p;
                          _usingSavedCard = false;
                        }),
                        onSelectCard: (card) => setState(() {
                          _selectedCard = card;
                          _usingSavedCard = true;
                        }),
                        onManageCards: () => context.push('/payment-methods'),
                      ),
                      const SizedBox(height: 18),
                      CheckoutOrderItemsCard(
                        cartState: cartState,
                        lang: lang,
                        currencyMode: currencyMode,
                      ),
                      const SizedBox(height: 14),
                      CheckoutSummaryCard(
                        subtotal: cartState.afterDiscount,
                        shippingFee: shippingFee,
                        grandTotal: grandTotal,
                        carrierName: carrierLabel,
                        isKm: isKm,
                        currencyMode: currencyMode,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CheckoutBottomBar(
        grandTotal: grandTotal,
        isKm: isKm,
        currencyMode: currencyMode,
        submitting: _submitting,
        onSubmit: () => _placeOrder(activeAddress),
      ),
    );
  }
}
