import 'package:material_ui/material_ui.dart';

import '../order_repository.dart';

class OrdersSpotlightCard extends StatelessWidget {
  final OrderModel order;
  final String effectiveStatus;
  final bool isKm;
  final VoidCallback onTrackTap;

  const OrdersSpotlightCard({
    super.key,
    required this.order,
    required this.effectiveStatus,
    required this.isKm,
    required this.onTrackTap,
  });

  String _carrierLabel(String raw) {
    final upper = raw.toUpperCase();
    if (upper.contains('JND') ||
        upper.contains('J&T') ||
        upper.contains('JNT')) {
      return 'J&T Express';
    }
    return 'VET Express';
  }

  int _stepIndex(String status) {
    return switch (status) {
      'Processing' => 0,
      'Confirmed' => 1,
      'Shipped' => 2,
      'Delivered' => 3,
      _ => 1,
    };
  }

  @override
  Widget build(BuildContext context) {
    final activeStep = _stepIndex(effectiveStatus);
    final carrier = _carrierLabel(order.carrier);
    final stepLabels = isKm
        ? const ['បានបញ្ជាក់', 'វេចខ្ចប់រួច', 'កំពុងដឹក', 'បានទទួល']
        : const ['Confirmed', 'Packed', 'Shipping', 'Delivered'];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF93C5FD),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isKm ? 'ដឹកជញ្ជូនដល់ថ្ងៃនេះ' : 'Arriving Today',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '#${order.id}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      effectiveStatus == 'Shipped'
                          ? (isKm
                                ? 'កំពុងដឹកជញ្ជូនដល់អ្នក'
                                : 'Out for delivery')
                          : (isKm
                                ? 'កំពុងរៀបចំដឹកជញ្ជូន'
                                : 'Preparing shipment'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isKm
                          ? '$carrier • មកដល់ម៉ោង 4:30 ល្ងាច'
                          : '$carrier • Est. arrival 4:30 PM',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1D4ED8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onTrackTap,
                child: Text(
                  isKm ? 'តាមដានផ្ទាល់' : 'Live Track',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(4, (i) {
              final reached = i <= activeStep;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: reached
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, (i) {
              final isCurrent = i == activeStep;
              return Text(
                stepLabels[i],
                style: TextStyle(
                  color: isCurrent
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.72),
                  fontSize: 11,
                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
