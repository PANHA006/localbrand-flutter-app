import 'package:material_ui/material_ui.dart';

class DeliveryCarrierOption {
  final String name;
  final String assetPath;

  const DeliveryCarrierOption({required this.name, required this.assetPath});
}

const kDeliveryCarriers = [
  DeliveryCarrierOption(
    name: 'VET Express',
    assetPath: 'assets/images/carriers/vet_express.png',
  ),
  DeliveryCarrierOption(
    name: 'J&T Express',
    assetPath: 'assets/images/carriers/jnt_express.jpg',
  ),
];

class DeliveryCarrierTile extends StatelessWidget {
  const DeliveryCarrierTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DeliveryCarrierOption option;
  final bool selected;
  final VoidCallback onTap;

  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : _surfaceBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _royalBlue : Colors.grey.shade200,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                option.assetPath,
                width: 26,
                height: 26,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                option.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? _royalBlue : Colors.black87,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
