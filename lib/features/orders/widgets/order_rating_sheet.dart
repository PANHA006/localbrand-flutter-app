import 'package:material_ui/material_ui.dart';

Future<int?> showOrderRatingSheet(
  BuildContext context, {
  required String orderId,
  required bool isKm,
  int initialStars = 5,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _OrderRatingSheetBody(
      orderId: orderId,
      isKm: isKm,
      initialStars: initialStars,
    ),
  );
}

class _OrderRatingSheetBody extends StatefulWidget {
  final String orderId;
  final bool isKm;
  final int initialStars;

  const _OrderRatingSheetBody({
    required this.orderId,
    required this.isKm,
    required this.initialStars,
  });

  @override
  State<_OrderRatingSheetBody> createState() => _OrderRatingSheetBodyState();
}

class _OrderRatingSheetBodyState extends State<_OrderRatingSheetBody> {
  late int _stars;
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stars = widget.initialStars;
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
            widget.isKm
                ? 'វាយតម្លៃការកុម្ម៉ង់ #${widget.orderId}'
                : 'Rate Order #${widget.orderId}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            widget.isKm
                ? 'ទទួលបាន +50 BluePoints សម្រាប់ការវាយតម្លៃរបស់អ្នក'
                : 'Earn +50 BluePoints for your review',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2563EB),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final starValue = i + 1;
              final filled = starValue <= _stars;
              return IconButton(
                iconSize: 36,
                onPressed: () => setState(() => _stars = starValue),
                icon: Icon(
                  filled ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: filled
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFCBD5E1),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: widget.isKm
                  ? 'មតិយោបល់ (ស្រេចចិត្ត)'
                  : 'Comment (Optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(_stars),
            child: Text(
              widget.isKm
                  ? 'ដាក់ស្នើ (+50 BluePoints)'
                  : 'Submit (+50 BluePoints)',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
