import 'package:material_ui/material_ui.dart';

/// ផ្ទាំងបង្ហាញការបង់ប្រាក់ KHQR ជោគជ័យ (`បង់ប្រាក់ជោគជ័យ!`)។
Future<void> showKhqrSuccessSheet({
  required BuildContext context,
  required String merchantName,
  required String orderNumber,
  required String formattedAmount,
  required bool isKm,
  required VoidCallback onTrackOrder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Color(0xFF10B981),
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Text(
                'KHQR Verified',
                style: TextStyle(
                  color: Color(0xFF059669),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isKm ? 'បង់ប្រាក់ជោគជ័យ!' : 'Payment Successful!',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              isKm
                  ? 'ទំនិញត្រូវបានកាត់ពីស្តុក និងកំពុងរៀបចំដឹកជញ្ជូនជូនអ្នក'
                  : 'Stock has been confirmed and your order is being prepared',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(ctx).brightness == Brightness.dark
                    ? const Color(0xFF13203B)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _SummaryLine(
                    label: isKm ? 'ហាងទំនិញ (Merchant)' : 'Merchant',
                    value: merchantName,
                  ),
                  const SizedBox(height: 8),
                  _SummaryLine(
                    label: isKm ? 'លេខកុម្ម៉ង់ (Order ID)' : 'Order ID',
                    value: '#$orderNumber',
                    valueColor: const Color(0xFF2563EB),
                  ),
                  const SizedBox(height: 8),
                  _SummaryLine(
                    label: isKm ? 'វិធីទូទាត់' : 'Method',
                    value: 'KHQR / Bakong',
                  ),
                  const Divider(height: 18),
                  _SummaryLine(
                    label: isKm ? 'ទឹកប្រាក់បានបង់' : 'Total Paid',
                    value: formattedAmount,
                    valueColor: const Color(0xFF059669),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  onTrackOrder();
                },
                child: Text(
                  isKm ? 'តាមដានការកុម្ម៉ង់ (Track Order)' : 'Track Order',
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

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _SummaryLine({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 13 : 12,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: bold ? null : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 14.5 : 12.5,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
