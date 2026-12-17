import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/product_image.dart';
import '../order_repository.dart';

class OrderCountTabChip extends StatelessWidget {
  const OrderCountTabChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1D4ED8) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? const Color(0xFF1D4ED8) : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.25)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.isKm,
    required this.onTapDetails,
    required this.onTapCancel,
    required this.onTapReview,
    required this.onTapBuyAgain,
  });

  final OrderModel order;
  final bool isKm;
  final VoidCallback onTapDetails;
  final VoidCallback onTapCancel;
  final VoidCallback onTapReview;
  final VoidCallback onTapBuyAgain;

  static const Color _royalBlue = Color(0xFF1D4ED8);

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM dd, yyyy').format(order.createdAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${order.id}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$dateStr · ${order.itemsCount} ${isKm ? 'មុខ' : (order.itemsCount == 1 ? 'item' : 'items')}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
              OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child:
                        order.items.isNotEmpty &&
                            order.items.first.image.isNotEmpty
                        ? ProductImage(
                            source: order.items.first.image,
                            width: 56,
                            height: 56,
                          )
                        : const Icon(
                            Icons.shopping_bag_outlined,
                            color: _royalBlue,
                            size: 26,
                          ),
                  ),
                  if (order.itemsCount > 1)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '+${order.itemsCount - 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.items.isNotEmpty &&
                              order.items.first.name.isNotEmpty
                          ? order.items.first.name
                          : order.carrier,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.province} · ${order.paymentMethod}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.isDelivered
                          ? (isKm ? 'បានដឹកជញ្ជូនរួច' : 'Delivered')
                          : order.isCancelled
                          ? (isKm ? 'បានបោះបង់' : 'Cancelled')
                          : '${order.paymentStatus} · $dateStr',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _royalBlue,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${order.totalUsd.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (order.isCancelled)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: _royalBlue,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onTapBuyAgain,
                child: Text(
                  isKm ? 'ទិញម្តងទៀត' : 'Reorder Items',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            )
          else if (order.isDelivered)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _royalBlue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onTapBuyAgain,
                    child: Text(
                      isKm ? 'ទិញម្តងទៀត' : 'Buy Again',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: order.rating != null
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFF1F5F9),
                    foregroundColor: order.rating != null
                        ? const Color(0xFF15803D)
                        : Colors.black87,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: order.rating != null ? null : onTapReview,
                  icon: Icon(
                    order.rating != null
                        ? Icons.check_circle_outline
                        : Icons.star_outline_rounded,
                    size: 16,
                  ),
                  label: Text(
                    order.rating != null
                        ? (isKm ? 'បានវាយតម្លៃ' : 'Rated')
                        : (isKm ? 'វាយតម្លៃ' : 'Rate Order'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _royalBlue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: onTapDetails,
                    child: Text(
                      isKm ? 'តាមដានកញ្ចប់' : 'Track Package',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: order.status == 'Processing'
                        ? const Color(0xFFF1F5F9)
                        : (order.rating != null
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFF1F5F9)),
                    foregroundColor: order.status == 'Processing'
                        ? Colors.black87
                        : (order.rating != null
                              ? const Color(0xFF15803D)
                              : Colors.black87),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: order.status == 'Processing'
                      ? onTapCancel
                      : (order.rating != null ? null : onTapReview),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (order.status != 'Processing' &&
                          order.rating != null) ...[
                        const Icon(Icons.check_circle_outline, size: 16),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        order.status == 'Processing'
                            ? (isKm ? 'បោះបង់' : 'Cancel')
                            : (order.rating != null
                                  ? (isKm ? 'បានវាយតម្លៃ' : 'Rated')
                                  : (isKm ? 'វាយតម្លៃ' : 'Rate')),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      'Delivered' => (
        const Color(0xFFDCFCE7),
        const Color(0xFF15803D),
        'Delivered',
      ),
      'Shipped' => (
        const Color(0xFFDBEAFE),
        const Color(0xFF1D4ED8),
        'Out for Delivery',
      ),
      'Confirmed' => (
        const Color(0xFFE0E7FF),
        const Color(0xFF4338CA),
        'Confirmed',
      ),
      'Cancelled' => (
        const Color(0xFFF1F5F9),
        const Color(0xFF64748B),
        'Cancelled',
      ),
      _ => (const Color(0xFFEFF6FF), const Color(0xFF1D4ED8), 'Processing'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class OrderInfoRow extends StatelessWidget {
  const OrderInfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
