import 'package:material_ui/material_ui.dart';

class ShopHeaderControls extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool isKm;
  final String sortLabel;
  final VoidCallback onOpenSort;

  const ShopHeaderControls({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.isKm,
    required this.sortLabel,
    required this.onOpenSort,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: isDark ? const Color(0xFF0F1C38) : Colors.white,
              prefixIcon: const Icon(Icons.search_rounded, size: 19),
              hintText: isKm
                  ? 'ស្វែងរកទំនិញ, អាវយឺត, កាបូប, ស្បែកជើង...'
                  : 'Search tees, bags, shoes...',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpenSort,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF271F0E) : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF78350F)
                    : const Color(0xFFFDE68A),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sort_rounded,
                  size: 17,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 5),
                Text(
                  sortLabel,
                  style: const TextStyle(
                    color: Color(0xFFB45309),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
