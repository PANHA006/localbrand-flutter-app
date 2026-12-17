import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';

class CheckoutCarrierSection extends StatelessWidget {
  const CheckoutCarrierSection({
    super.key,
    required this.selected,
    required this.isKm,
    required this.onChanged,
  });

  final ShippingCarrier selected;
  final bool isKm;
  final ValueChanged<ShippingCarrier> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CarrierCard(
            title: 'VET Express',
            subtitle: isKm
                ? 'វីរៈ ប៊ុនថាំ • ១–២ ថ្ងៃ'
                : 'Virak Buntham • 1–2 days',
            assetPath: 'assets/images/carriers/vet_express.png',
            selected: selected == ShippingCarrier.vet,
            onTap: () => onChanged(ShippingCarrier.vet),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _CarrierCard(
            title: 'J&T Express',
            subtitle: isKm ? 'ដឹករហ័សទូទាំងប្រទេស' : 'Nationwide Express',
            assetPath: 'assets/images/carriers/jnt_express.jpg',
            selected: selected == ShippingCarrier.jnt,
            onTap: () => onChanged(ShippingCarrier.jnt),
          ),
        ),
      ],
    );
  }
}

class _CarrierCard extends StatelessWidget {
  const _CarrierCard({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5F8FF) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    assetPath,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFCBD5E1),
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                color: selected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}
