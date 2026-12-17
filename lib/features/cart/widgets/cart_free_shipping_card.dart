import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';

class CartFreeShippingCard extends StatelessWidget {
  final double afterDiscountUsd;
  final double amountRemainingUsd;
  final bool isKm;
  final Color cardBg;
  final Color borderColor;

  const CartFreeShippingCard({
    super.key,
    required this.afterDiscountUsd,
    required this.amountRemainingUsd,
    required this.isKm,
    required this.cardBg,
    required this.borderColor,
  });

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    final progress = (afterDiscountUsd / kFreeShippingThreshold).clamp(
      0.0,
      1.0,
    );
    final pct = (progress * 100).round();
    final unlocked = amountRemainingUsd <= 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  color: _royalBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            unlocked
                                ? (isKm
                                      ? 'អ្នកទទួលបានការដឹកជញ្ជូនឥតគិតថ្លៃ!'
                                      : 'Free shipping unlocked!')
                                : (isKm
                                      ? 'ទិញបន្ថែម \$${amountRemainingUsd.toStringAsFixed(2)} ដើម្បីដឹកឥតគិតថ្លៃ'
                                      : 'Add \$${amountRemainingUsd.toStringAsFixed(2)} more for free shipping'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$pct%',
                          style: const TextStyle(
                            color: _royalBlue,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isKm
                          ? 'លក្ខខណ្ឌ៖ ទិញលើស \$50.00 ឬដឹកជញ្ជូនក្នុងភ្នំពេញ (បើមិនដូច្នោះ៖ VET \$2.00 / J&T \$2.50)'
                          : 'Condition: Spend \$50.00+ or Phnom Penh delivery (otherwise VET \$2.00 / J&T \$2.50)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(_royalBlue),
            ),
          ),
        ],
      ),
    );
  }
}
