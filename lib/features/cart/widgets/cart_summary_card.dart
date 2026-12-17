import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import 'summary_row.dart';

class CartSummaryCard extends StatelessWidget {
  final int totalCount;
  final double subtotalUsd;
  final double discountUsd;
  final String? appliedVoucher;
  final double shippingFeeUsd;
  final double grandTotalUsd;
  final CurrencyDisplayMode currencyMode;
  final bool isKm;
  final Color cardBg;
  final Color borderColor;

  const CartSummaryCard({
    super.key,
    required this.totalCount,
    required this.subtotalUsd,
    required this.discountUsd,
    required this.appliedVoucher,
    required this.shippingFeeUsd,
    required this.grandTotalUsd,
    required this.currencyMode,
    required this.isKm,
    required this.cardBg,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isKm ? 'សង្ខេបការកុម្ម៉ង់' : 'Order Summary',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 12),
          SummaryRow(
            label: isKm
                ? 'តម្លៃទំនិញសរុប ($totalCount)'
                : 'Subtotal ($totalCount)',
            value: formatPrice(subtotalUsd, currencyMode),
          ),
          if (discountUsd > 0) ...[
            const SizedBox(height: 8),
            SummaryRow(
              label:
                  appliedVoucher?.trim().toUpperCase() == kSupportedCouponCode
                  ? (isKm ? 'បញ្ចុះតម្លៃ (10%)' : 'Discount (10%)')
                  : (isKm ? 'បញ្ចុះតម្លៃ' : 'Discount'),
              value: '-${formatPrice(discountUsd, currencyMode)}',
              valueColor: const Color(0xFF16A34A),
            ),
          ],
          const SizedBox(height: 8),
          SummaryRow(
            label: isKm ? 'ការដឹកជញ្ជូន' : 'Shipping',
            value: shippingFeeUsd == 0
                ? (isKm ? 'ឥតគិតថ្លៃ' : 'Free')
                : formatPrice(shippingFeeUsd, currencyMode),
            valueColor: const Color(0xFF2563EB),
          ),
          const Divider(height: 24),
          SummaryRow(
            label: isKm ? 'តម្លៃប៉ាន់ស្មានសរុប' : 'Estimated Total',
            value: formatPrice(grandTotalUsd, currencyMode),
            bold: true,
            valueColor: const Color(0xFF2563EB),
          ),
        ],
      ),
    );
  }
}
