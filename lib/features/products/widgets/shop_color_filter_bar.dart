import 'package:material_ui/material_ui.dart';

class ShopColorFilterBar extends StatelessWidget {
  final String selectedColor;
  final bool isKm;
  final ValueChanged<String> onSelectColor;

  const ShopColorFilterBar({
    super.key,
    required this.selectedColor,
    required this.isKm,
    required this.onSelectColor,
  });

  static const _swatches = <(String, Color?)>[
    ('All', null),
    ('Black', Color(0xFF1E293B)),
    ('White', Color(0xFFFFFFFF)),
    ('Blue', Color(0xFF3B82F6)),
    ('Purple', Color(0xFF8B5CF6)),
    ('Gray', Color(0xFF94A3B8)),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isKm ? 'ជ្រើសតាមពណ៌ (Color):' : 'Filter by Color:',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: _swatches.map((entry) {
              final (name, color) = entry;
              final active = selectedColor == name;
              return Padding(
                padding: const EdgeInsets.only(left: 6),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onSelectColor(name),
                  child: Container(
                    width: 28,
                    height: 28,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active
                            ? const Color(0xFF2563EB)
                            : const Color(0xFFCBD5E1),
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        gradient: color == null
                            ? const SweepGradient(
                                colors: [
                                  Color(0xFFEF4444),
                                  Color(0xFFF59E0B),
                                  Color(0xFF10B981),
                                  Color(0xFF3B82F6),
                                  Color(0xFF8B5CF6),
                                  Color(0xFFEF4444),
                                ],
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
