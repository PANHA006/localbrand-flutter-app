import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/product_image.dart';
import '../order_repository.dart';

class RedesignedOrderCard extends StatelessWidget {
  final OrderModel order;
  final String effectiveStatus;
  final int? effectiveRating;
  final bool isKm;
  final VoidCallback onTap;
  final VoidCallback onTrackTap;
  final VoidCallback onConfirmReceivedTap;
  final VoidCallback onCancelTap;
  final VoidCallback onReorderTap;
  final VoidCallback onRateTap;

  const RedesignedOrderCard({
    super.key,
    required this.order,
    required this.effectiveStatus,
    required this.effectiveRating,
    required this.isKm,
    required this.onTap,
    required this.onTrackTap,
    required this.onConfirmReceivedTap,
    required this.onCancelTap,
    required this.onReorderTap,
    required this.onRateTap,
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

  String _paymentLabel(String method) {
    return switch (method.toUpperCase()) {
      'ABA' => 'ABA Bank',
      'ACLEDA' => 'ACLEDA',
      'COD' => isKm ? 'ទូទាត់ពេលទទួល (COD)' : 'Cash on Delivery',
      'CARD' || 'VISA' => 'Visa •••• 4242',
      _ => 'KHQR',
    };
  }

  (String, Color, Color) _statusBadge() {
    return switch (effectiveStatus) {
      'Shipped' => (
        isKm ? 'កំពុងដឹកជញ្ជូន' : 'In Transit',
        const Color(0xFFEFF6FF),
        _royalBlue,
      ),
      'Delivered' => (
        isKm ? 'បានទទួលទំនិញ' : 'Delivered',
        const Color(0xFFDCFCE7),
        const Color(0xFF15803D),
      ),
      'Cancelled' => (
        isKm ? 'បានបោះបង់' : 'Cancelled',
        const Color(0xFFF1F5F9),
        const Color(0xFF64748B),
      ),
      _ => (
        isKm ? 'កំពុងរៀបចំទំនិញ' : 'Preparing',
        const Color(0xFFFEF3C7),
        const Color(0xFFB45309),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (statusText, statusBg, statusFg) = _statusBadge();
    final carrier = _carrierLabel(order.carrier);
    final dateText = DateFormat('d MMM yyyy').format(order.createdAt);
    final totalItems = order.itemsCount > 0
        ? order.itemsCount
        : order.items.fold<int>(0, (sum, e) => sum + e.qty);
    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final extraCount = order.items.length > 1 ? order.items.length - 1 : 0;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top metadata row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '#${order.id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                carrier,
                                style: const TextStyle(
                                  color: _royalBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isKm
                              ? '$dateText • $totalItems មុខទំនិញ'
                              : '$dateText • $totalItems items',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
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
                      color: statusBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusFg,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Product preview + price
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 62,
                          height: 62,
                          child: firstItem != null && firstItem.image.isNotEmpty
                              ? ProductImage(
                                  source: firstItem.image,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: const Color(0xFFF1F5F9),
                                  child: const Icon(
                                    Icons.inventory_2_outlined,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                        ),
                      ),
                      if (extraCount > 0)
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '+$extraCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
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
                          firstItem?.name ??
                              (isKm ? 'ការកុម្ម៉ង់ទំនិញ' : 'Order Items'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          extraCount > 0
                              ? (isKm
                                    ? 'ចំនួន ${firstItem?.qty ?? 1} និង $extraCount មុខទៀត'
                                    : 'Qty ${firstItem?.qty ?? 1} and $extraCount more')
                              : (isKm
                                    ? 'ចំនួន ${firstItem?.qty ?? 1} • ${order.province}'
                                    : 'Qty ${firstItem?.qty ?? 1} • ${order.province}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${_paymentLabel(order.paymentMethod)} • ${effectiveStatus == 'Cancelled' ? (isKm ? 'សងប្រាក់វិញរួចរាល់' : 'Refunded') : (isKm ? 'តាមដានផ្ទាល់' : 'Live')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _royalBlue,
                                ),
                              ),
                            ),
                            Text(
                              '\$${order.totalUsd.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Action buttons per status
              _OrderCardActions(
                effectiveStatus: effectiveStatus,
                effectiveRating: effectiveRating,
                isKm: isKm,
                onTrackTap: onTrackTap,
                onRateTap: onRateTap,
                onCancelTap: onCancelTap,
                onReorderTap: onReorderTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCardActions extends StatelessWidget {
  final String effectiveStatus;
  final int? effectiveRating;
  final bool isKm;
  final VoidCallback onTrackTap;
  final VoidCallback onRateTap;
  final VoidCallback onCancelTap;
  final VoidCallback onReorderTap;

  const _OrderCardActions({
    required this.effectiveStatus,
    required this.effectiveRating,
    required this.isKm,
    required this.onTrackTap,
    required this.onRateTap,
    required this.onCancelTap,
    required this.onReorderTap,
  });

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    if (effectiveStatus == 'Cancelled') {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFEFF6FF),
            foregroundColor: _royalBlue,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: onReorderTap,
          child: Text(
            isKm ? 'បញ្ជាទិញម្តងទៀត' : 'Order Again',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      );
    }

    if (effectiveStatus == 'Delivered') {
      final rated = effectiveRating != null;
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _royalBlue,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onReorderTap,
              child: Text(
                isKm ? 'ទិញម្តងទៀត' : 'Buy Again',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: rated ? _royalBlue : const Color(0xFF334155),
                backgroundColor: rated ? const Color(0xFFEFF6FF) : null,
                side: BorderSide(
                  color: rated ? _royalBlue : const Color(0xFFE2E8F0),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onRateTap,
              child: Text(
                rated
                    ? (isKm ? 'បានវាយតម្លៃ ★' : 'Rated ★')
                    : (isKm ? 'វាយតម្លៃ ★' : 'Rate ★'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Active (Processing / Confirmed / Shipped)
    final isShipping = effectiveStatus == 'Shipped';
    final rated = effectiveRating != null;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _royalBlue,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onTrackTap,
            child: Text(
              isKm ? 'តាមដានទំនិញ' : 'Track Order',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: isShipping
              ? FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEFF6FF),
                    foregroundColor: _royalBlue,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onRateTap,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          rated
                              ? (isKm ? 'បានវាយតម្លៃ' : 'Rated')
                              : (isKm ? 'វាយតម្លៃ' : 'Rate'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Color(0xFFF59E0B),
                      ),
                    ],
                  ),
                )
              : OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF334155),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onCancelTap,
                  child: Text(
                    isKm ? 'បោះបង់' : 'Cancel',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
