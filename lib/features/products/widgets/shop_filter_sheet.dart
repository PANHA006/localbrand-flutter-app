import 'package:material_ui/material_ui.dart';

class ShopFilterResult {
  final String sort;
  final double maxPrice;
  final bool onlySale;

  const ShopFilterResult({
    required this.sort,
    required this.maxPrice,
    required this.onlySale,
  });
}

Future<ShopFilterResult?> showShopFilterSheet(
  BuildContext context, {
  required bool isKm,
  required String currentSort,
  required double currentMaxPrice,
  required bool currentOnlySale,
}) {
  return showModalBottomSheet<ShopFilterResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ShopFilterSheetBody(
      isKm: isKm,
      initialSort: currentSort,
      initialMaxPrice: currentMaxPrice,
      initialOnlySale: currentOnlySale,
    ),
  );
}

class _ShopFilterSheetBody extends StatefulWidget {
  final bool isKm;
  final String initialSort;
  final double initialMaxPrice;
  final bool initialOnlySale;

  const _ShopFilterSheetBody({
    required this.isKm,
    required this.initialSort,
    required this.initialMaxPrice,
    required this.initialOnlySale,
  });

  @override
  State<_ShopFilterSheetBody> createState() => _ShopFilterSheetBodyState();
}

class _ShopFilterSheetBodyState extends State<_ShopFilterSheetBody> {
  late String _sort;
  late double _maxPrice;
  late bool _onlySale;

  @override
  void initState() {
    super.initState();
    _sort = widget.initialSort;
    _maxPrice = widget.initialMaxPrice.clamp(5.0, 60.0);
    _onlySale = widget.initialOnlySale;
  }

  @override
  Widget build(BuildContext context) {
    final isKm = widget.isKm;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isKm ? 'តម្រៀប & ចម្រោះទំនិញ' : 'Sort & Filter',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            isKm ? 'តម្រៀបតាម' : 'Sort by',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(isKm ? 'ពេញនិយម' : 'Featured'),
                selected: _sort == 'featured',
                onSelected: (_) => setState(() => _sort = 'featured'),
              ),
              ChoiceChip(
                label: Text(isKm ? 'តម្លៃទាប → ខ្ពស់' : 'Price: Low → High'),
                selected: _sort == 'low-high',
                onSelected: (_) => setState(() => _sort = 'low-high'),
              ),
              ChoiceChip(
                label: Text(isKm ? 'តម្លៃខ្ពស់ → ទាប' : 'Price: High → Low'),
                selected: _sort == 'high-low',
                onSelected: (_) => setState(() => _sort = 'high-low'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isKm ? 'តម្លៃអតិបរមា' : 'Max Price',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                '\$${_maxPrice.round()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          Slider(
            value: _maxPrice,
            min: 5,
            max: 60,
            divisions: 11,
            activeColor: const Color(0xFF2563EB),
            onChanged: (v) => setState(() => _maxPrice = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              isKm ? 'បង្ហាញតែទំនិញបញ្ចុះតម្លៃ' : 'Show deals only',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            value: _onlySale,
            activeThumbColor: const Color(0xFF2563EB),
            onChanged: (v) => setState(() => _onlySale = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(
                      context,
                      const ShopFilterResult(
                        sort: 'featured',
                        maxPrice: 60,
                        onlySale: false,
                      ),
                    );
                  },
                  child: Text(isKm ? 'សម្អាត' : 'Reset'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(
                      context,
                      ShopFilterResult(
                        sort: _sort,
                        maxPrice: _maxPrice,
                        onlySale: _onlySale,
                      ),
                    );
                  },
                  child: Text(
                    isKm ? 'អនុវត្ត' : 'Apply',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
