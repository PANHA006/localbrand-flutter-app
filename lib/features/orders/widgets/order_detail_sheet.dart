import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/product_image.dart';
import '../order_repository.dart';

Future<void> showOrderDetailSheet(
  BuildContext context, {
  required OrderModel order,
  required String effectiveStatus,
  required bool isKm,
  required VoidCallback onConfirmReceived,
  required VoidCallback onReorder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFFF8FAFC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _OrderDetailSheetBody(
      order: order,
      effectiveStatus: effectiveStatus,
      isKm: isKm,
      onConfirmReceived: () {
        Navigator.pop(ctx);
        onConfirmReceived();
      },
      onReorder: () {
        Navigator.pop(ctx);
        onReorder();
      },
    ),
  );
}

class _OrderDetailSheetBody extends StatelessWidget {
  final OrderModel order;
  final String effectiveStatus;
  final bool isKm;
  final VoidCallback onConfirmReceived;
  final VoidCallback onReorder;

  const _OrderDetailSheetBody({
    required this.order,
    required this.effectiveStatus,
    required this.isKm,
    required this.onConfirmReceived,
    required this.onReorder,
  });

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

  int _stepIndex() {
    return switch (effectiveStatus) {
      'Processing' => 1,
      'Confirmed' => 2,
      'Shipped' => 3,
      'Delivered' => 4,
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final carrier = _carrierLabel(order.carrier);
    final trackingCode = _trackingCode();
    final step = _stepIndex();
    final timeStr = DateFormat('d MMM, h:mm a').format(order.createdAt);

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

    final statusTitle = switch (effectiveStatus) {
      'Delivered' => isKm ? 'បានទទួលទំនិញរួចរាល់' : 'Delivered',
      'Cancelled' => isKm ? 'បានបោះបង់' : 'Cancelled',
      'Shipped' => isKm ? 'កំពុងដឹកជញ្ជូន' : 'In Transit',
      _ => isKm ? 'កំពុងរៀបចំទំនិញ' : 'Preparing',
    };

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.55,
      builder: (_, scrollCtrl) => Column(
        children: [
          // Sheet Header
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isKm ? 'ព័ត៌មានលម្អិតការកុម្ម៉ង់' : 'Order Details',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '#${order.id}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _royalBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_all_outlined, size: 22),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: trackingCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('បានចម្លង $trackingCode')),
                    );
                  },
                ),
              ],
            ),
          ),

          // Scrollable content
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                // Status & Tracking Code Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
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
                                  isKm ? 'ស្ថានភាពការកុម្ម៉ង់' : 'Order Status',
                                  style: const TextStyle(
                                    fontSize: 11.5,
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: trackingCode),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('បានចម្លង $trackingCode'),
                                  ),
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
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isKm
                            ? 'ដំណើរការដឹកជញ្ជូន (TRACKING)'
                            : 'TRACKING TIMELINE',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (var i = 0; i < timeline.length; i++)
                        _TimelineRow(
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
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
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
                          isKm
                              ? 'គ្មានទិន្នន័យមុខទំនិញលម្អិត'
                              : 'No itemized list',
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
                                          child: const Icon(
                                            Icons.image_outlined,
                                          ),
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
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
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
                      _SummaryRow(
                        label: isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Method',
                        value: order.paymentMethod,
                      ),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: isKm
                            ? 'សេវាដឹកជញ្ជូន ($carrier)'
                            : 'Delivery ($carrier)',
                        value: isKm ? 'ឥតគិតថ្លៃ' : 'Free',
                        valueColor: const Color(0xFF16A34A),
                      ),
                      const Divider(height: 20),
                      _SummaryRow(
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
          ),

          // Sticky bottom bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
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
                    onPressed:
                        effectiveStatus == 'Delivered' ||
                            effectiveStatus == 'Cancelled'
                        ? onReorder
                        : onConfirmReceived,
                    child: Text(
                      effectiveStatus == 'Delivered' ||
                              effectiveStatus == 'Cancelled'
                          ? (isKm ? 'ទិញម្តងទៀត' : 'Order Again')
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
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final bool done;
  final bool active;
  final bool isLast;

  const _TimelineRow({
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _SummaryRow({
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
