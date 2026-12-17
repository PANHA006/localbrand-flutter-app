import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignInRequiredView extends StatelessWidget {
  final bool isKm;

  const SignInRequiredView({super.key, required this.isKm});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 60),
              const SizedBox(height: 16),
              Text(
                isKm ? 'សូមចូលគណនីជាមុន' : 'Please sign in first',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isKm
                    ? 'ការកុម្ម៉ង់ត្រូវភ្ជាប់ទៅគណនីរបស់អ្នក ដើម្បីមើលប្រវត្តិ និងតាមដានការដឹកជញ្ជូន។'
                    : 'Orders are linked to your account so you can track them later.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/auth'),
                  child: Text(isKm ? 'ចូលគណនី' : 'Sign in'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
