import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// ផ្ទាំងបង្ហាញពេលបញ្ជីចង់បាននៅទទេ (រក្សាទុកតែ Icon, អក្សរ និងប៊ូតុង)។
class WishlistEmptyView extends StatelessWidget {
  final Color pageBg;
  final String title;
  final String buttonLabel;

  const WishlistEmptyView({
    super.key,
    required this.pageBg,
    required this.title,
    required this.buttonLabel,
  });

  static const Color _blueAccent = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pageBg,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: _blueAccent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      size: 34,
                      color: _blueAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/shop'),
                    child: Text(buttonLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
