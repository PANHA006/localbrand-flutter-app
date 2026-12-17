import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import '../products/product_model.dart';
import 'controllers/orders_ui_controller.dart';
import 'order_repository.dart';
import 'widgets/order_rating_sheet.dart';

class OrderDetailScreen extends ConsumerWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  static const Color _royalBlue = Color(0xFF2563EB);

  String _carrierLabel(String raw) {
    final upper = raw.toUpperCase();
    if (upper.contains('JND') ||
        upper.contains('J&T') ||
        upper.contains('JNT')) {
      return 'J&T Express';
    }
    return 'VET Express';
  }

  String _trackingCode() {
    final prefix = _carrierLabel(order.carrier).startsWith('J&T')
        ? 'JNT'
        : 'VET';
    final numeric = order.id.replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
    final suffix = numeric.length > 6
        ? numeric.substring(numeric.length - 6)
        : numeric;
    return '$prefix-${suffix.isEmpty ? '884920' : suffix}KH';
  }

  int _stepIndex(String effectiveStatus) {
    return switch (effectiveStatus) {
      'Processing' => 1,
      'Confirmed' => 2,
      'Shipped' => 3,
      'Delivered' => 4,
      _ => 0,
    };
  }

  void _reorder(BuildContext context, WidgetRef ref, bool isKm) {
    final cartNotifier = ref.read(cartProvider.notifier);
    if (order.items.isEmpty) {
      context.go('/shop');
      return;
    }
    for (var idx = 0; idx < order.items.length; idx++) {
      final item = order.items[idx];
      final product = Product(
        id: 900000 + order.id.hashCode.abs() % 90000 + idx,
        name: item.name,
        nameKm: item.name,
        category: 'Order',
        categoryKm: 'ទំនិញ',
        price: item.priceUsd,
        image: item.image,
        tag: '',
        tagKm: '',
        color: '',
        colorKm: '',
        stock: 99,
        description: '',
        descriptionKm: '',
      );
      cartNotifier.add(product, quantity: item.qty);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isKm
              ? 'បានបន្ថែមទំនិញពី #${order.id} ចូលកន្ត្រក'
              : 'Added items from #${order.id} to cart',
        ),
      ),
    );
    context.go('/cart');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKm = ref.watch(langProvider) == 'km';
    final ui = ref.watch(ordersUiProvider);
    final uiNotifier = ref.read(ordersUiProvider.notifier);

    final effectiveStatus = ui.effectiveStatus(order);
    final effectiveRating = ui.effectiveRating(order);
    final carrier = _carrierLabel(order.carrier);
    final trackingCode = _trackingCode();
    final step = _stepIndex(effectiveStatus);
    final timeStr = DateFormat('d MMM, h:mm a').format(order.createdAt);

    final statusTitle = switch (effectiveStatus) {
      'Delivered' => isKm ? 'បានទទួលទំនិញរួចរាល់' : 'Delivered',
      'Cancelled' => isKm ? 'បានបោះបង់' : 'Cancelled',
      'Shipped' => isKm ? 'កំពុងដឹកជញ្ជូន' : 'In Transit',
      _ => isKm ? 'កំពុងរៀបចំទំនិញ' : 'Preparing',
    };

    final timeline = [
      (
        isKm ? 'កំពុងដឹកជញ្ជូនដល់អតិថិជន' : 'Out for delivery',
        isKm
            ? 'អ្នកដឹកជញ្ជូន $carrier កំពុងធ្វើដំណើរទៅកាន់ ${order.province}'
            : '$carrier courier is heading to ${order.province}',
        isKm ? 'ថ្ងៃនេះ' : 'Today',
        step >= 3,
        step == 3,
      ),
      (
        isKm
            ? 'បានមកដល់សាខា ${order.province}'
            : 'Arrived at ${order.province} hub',
        isKm
            ? 'ទំនិញត្រូវបានតម្រៀបសម្រាប់ដឹកជញ្ជូនរហ័ស'
            : 'Sorted for express delivery',
        timeStr,
        step >= 2,
        step == 2,
      ),
      (
        isKm
            ? 'បានវេចខ្ចប់ និងប្រគល់ជូន $carrier'
            : 'Packed & handed to $carrier',
        isKm
            ? 'បានត្រួតពិនិត្យគុណភាព និងវេចខ្ចប់រួចរាល់'
            : 'Quality checked and sealed',
        timeStr,
        step >= 1,
        step == 1,
      ),
      (
        isKm ? 'បានបញ្ជាក់ការកុម្ម៉ង់' : 'Order confirmed',
        isKm
            ? 'បានបញ្ជាក់ការកុម្ម៉ង់ដោយជោគជ័យ (${order.paymentMethod})'
            : 'Confirmed via ${order.paymentMethod}',
        timeStr,
        step >= 1,
        false,
      ),
    ];

    final itemsSubtotal = order.items.fold<double>(
      0,
      (sum, item) => sum + (item.priceUsd * item.qty),
    );
    final displaySubtotal = itemsSubtotal > 0 ? itemsSubtotal : order.totalUsd;

    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;
    final borderColor = theme.colorScheme.outline;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: SubPageAppBar(
        title: isKm ? 'ព័ត៌មានលម្អិតការកុម្ម៉ង់' : 'Order Details',
        onBack: () => context.canPop() ? context.pop() : context.go('/orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, size: 22),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: trackingCode));
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('បានចម្លង $trackingCode')));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // Status & Tracking Code Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isKm
                                ? 'ស្ថានភាពការកុម្ម៉ង់ • #${order.id}'
                                : 'Order Status • #${order.id}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            statusTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        isKm ? 'ថ្ងៃនេះ • 4:30 PM' : 'Today • 4:30 PM',
                        style: const TextStyle(
                          color: _royalBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$carrier • ${order.province}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: _royalBlue,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isKm
                                  ? 'លេខដឹកជញ្ជូន៖ $trackingCode'
                                  : 'Tracking: $trackingCode',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: trackingCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('បានចម្លង $trackingCode')),
                          );
                        },
                        child: Text(
                          isKm ? 'ចម្លង' : 'Copy',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Vertical Tracking Timeline
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm ? 'ដំណើរការដឹកជញ្ជូន (TRACKING)' : 'TRACKING TIMELINE',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < timeline.length; i++)
                  _DetailTimelineRow(
                    title: timeline[i].$1,
                    subtitle: timeline[i].$2,
                    time: timeline[i].$3,
                    done: timeline[i].$4,
                    active: timeline[i].$5,
                    isLast: i == timeline.length - 1,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Itemized Receipt
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm
                      ? 'មុខទំនិញ (${order.items.length})'
                      : 'Items (${order.items.length})',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 12),
                if (order.items.isEmpty)
                  Text(
                    isKm ? 'គ្មានទិន្នន័យមុខទំនិញលម្អិត' : 'No itemized list',
                    style: const TextStyle(color: Color(0xFF64748B)),
                  )
                else
                  for (var i = 0; i < order.items.length; i++) ...[
                    if (i > 0) const Divider(height: 20),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: order.items[i].image.isNotEmpty
                                ? ProductImage(
                                    source: order.items[i].image,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    color: const Color(0xFFF1F5F9),
                                    child: const Icon(Icons.image_outlined),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.items[i].name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                isKm
                                    ? 'ចំនួន ${order.items[i].qty}'
                                    : 'Qty ${order.items[i].qty}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${(order.items[i].priceUsd * order.items[i].qty).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Shipping Address & Payment Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm ? 'អាសយដ្ឋានដឹកជញ្ជូន' : 'Shipping Address',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${order.customerName} • ${order.phone}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    order.address,
                    order.district,
                    order.province,
                  ].where((s) => s.trim().isNotEmpty).join(', '),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                const Divider(height: 24),
                _DetailSummaryRow(
                  label: isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Method',
                  value: order.paymentMethod,
                ),
                const SizedBox(height: 6),
                _DetailSummaryRow(
                  label: isKm ? 'តម្លៃទំនិញសរុប' : 'Items Subtotal',
                  value: '\$${displaySubtotal.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 6),
                _DetailSummaryRow(
                  label: isKm
                      ? 'សេវាដឹកជញ្ជូន ($carrier)'
                      : 'Delivery ($carrier)',
                  value: isKm ? 'ឥតគិតថ្លៃ' : 'Free',
                  valueColor: const Color(0xFF16A34A),
                ),
                const Divider(height: 20),
                _DetailSummaryRow(
                  label: isKm ? 'ទឹកប្រាក់សរុប' : 'Total',
                  value: '\$${order.totalUsd.toStringAsFixed(2)}',
                  bold: true,
                  valueColor: _royalBlue,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: BoxDecoration(
            color: cardColor,
            border: Border(top: BorderSide(color: borderColor)),
          ),
          child: Row(
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isKm
                            ? 'សូមទាក់ទងជំនួយ BlueCart តាមលេខ 096 985 9006'
                            : 'Contact BlueCart support: 096 985 9006',
                      ),
                    ),
                  );
                },
                child: Text(
                  isKm ? 'ជំនួយ' : 'Help',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _royalBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    if (effectiveStatus == 'Cancelled' ||
                        (effectiveStatus == 'Delivered' &&
                            effectiveRating != null)) {
                      _reorder(context, ref, isKm);
                      return;
                    }
                    if (effectiveStatus == 'Delivered') {
                      final stars = await showOrderRatingSheet(
                        context,
                        orderId: order.id,
                        isKm: isKm,
                      );
                      if (stars != null) {
                        final bonus = await uiNotifier.rateOrder(
                          order.id,
                          stars,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                bonus > 0
                                    ? (isKm
                                          ? 'អរគុណ! ទទួលបាន +$bonus BluePoints'
                                          : 'Thanks! Earned +$bonus BluePoints')
                                    : (isKm
                                          ? 'បានធ្វើបច្ចុប្បន្នភាពការវាយតម្លៃ'
                                          : 'Rating updated'),
                              ),
                            ),
                          );
                        }
                      }
                      return;
                    }
                    await uiNotifier.confirmReceived(order.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isKm
                                ? 'បានបញ្ជាក់ការទទួលទំនិញ #${order.id} រួចរាល់'
                                : 'Confirmed receipt for #${order.id}',
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    effectiveStatus == 'Cancelled' ||
                            (effectiveStatus == 'Delivered' &&
                                effectiveRating != null)
                        ? (isKm ? 'ទិញម្តងទៀត' : 'Order Again')
                        : effectiveStatus == 'Delivered'
                        ? (isKm ? 'វាយតម្លៃផ្កាយ ★' : 'Rate Order ★')
                        : (isKm
                              ? 'បញ្ជាក់ថាបានទទួលទំនិញ ✓'
                              : 'Confirm Received ✓'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailTimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final bool done;
  final bool active;
  final bool isLast;

  const _DetailTimelineRow({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.done,
    required this.active,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: active ? 18 : 14,
                  height: active ? 18 : 14,
                  decoration: BoxDecoration(
                    color: active
                        ? blue
                        : (done
                              ? const Color(0xFF93C5FD)
                              : const Color(0xFFE2E8F0)),
                    shape: BoxShape.circle,
                    border: active
                        ? Border.all(color: const Color(0xFFDBEAFE), width: 4)
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: done
                          ? const Color(0xFFBFDBFE)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: active ? blue : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _DetailSummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 14.5 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: bold ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 13,
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
