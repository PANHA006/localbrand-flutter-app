import 'package:material_ui/material_ui.dart';

class CartCouponCard extends StatelessWidget {
  final TextEditingController controller;
  final String? appliedVoucher;
  final int availableCount;
  final bool isKm;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onViewAll;
  final VoidCallback onApply;
  final VoidCallback onClear;

  const CartCouponCard({
    super.key,
    required this.controller,
    required this.appliedVoucher,
    this.availableCount = 0,
    required this.isKm,
    required this.cardBg,
    required this.borderColor,
    required this.onViewAll,
    required this.onApply,
    required this.onClear,
  });

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    final hasVoucher = appliedVoucher != null && appliedVoucher!.isNotEmpty;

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
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_offer_outlined,
                  color: _royalBlue,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isKm ? 'កូដ និងប័ណ្ណបញ្ចុះតម្លៃ' : 'Promo Code & Vouchers',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              TextButton(
                onPressed: onViewAll,
                child: Text(
                  isKm
                      ? 'មើលទាំងអស់ ($availableCount)'
                      : 'View all ($availableCount)',
                  style: const TextStyle(
                    color: _royalBlue,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: isKm
                        ? 'បញ្ចូលកូដ (ឧ. WELCOME10)'
                        : 'Enter code (e.g. WELCOME10)',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: hasVoucher
                      ? const Color(0xFFEF4444)
                      : _royalBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: hasVoucher ? onClear : onApply,
                child: Text(
                  hasVoucher
                      ? (isKm ? 'ដកចេញ' : 'Remove')
                      : (isKm ? 'យល់ព្រម' : 'Apply'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
