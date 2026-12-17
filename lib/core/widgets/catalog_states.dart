import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';

/// ស្ថានភាពកំពុងទាញទិន្នន័យពី API។
class CatalogLoadingView extends StatelessWidget {
  final bool isKm;
  final String? message;

  const CatalogLoadingView({super.key, required this.isKm, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(height: 16),
            Text(
              message ?? (isKm ? 'កំពុងទាញទិន្នន័យ...' : 'Loading products...'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ស្ថានភាពបរាជ័យ ជាមួយប៊ូតុងព្យាយាមម្តងទៀត។
/// មិនបង្ហាញទិន្នន័យសាកល្បងជំនួសឡើយ។
class CatalogErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  final bool isKm;

  const CatalogErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    required this.isKm,
  });

  String get _title {
    final api = error is ApiException ? error as ApiException : null;
    if (api != null && api.isDbDown) {
      return isKm ? 'ប្រព័ន្ធកំពុងថែទាំ' : 'Service temporarily unavailable';
    }
    if (api != null && api.isNetworkError) {
      return isKm ? 'មិនអាចភ្ជាប់ server' : 'Cannot reach the server';
    }
    return isKm ? 'ទាញទិន្នន័យមិនបាន' : 'Could not load products';
  }

  String get _detail {
    final api = error is ApiException ? error as ApiException : null;
    if (api != null && api.isDbDown) {
      return isKm
          ? 'ទិន្នន័យមិនអាចភ្ជាប់បានទេ។ សូមព្យាយាមម្តងទៀតនៅពេលក្រោយ។'
          : 'The database is not reachable right now. Please try again shortly.';
    }
    if (api != null && api.isNetworkError) {
      return isKm
          ? 'សូមពិនិត្យការតភ្ជាប់អ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។'
          : 'Check your internet connection and try again.';
    }
    return isKm ? 'សូមព្យាយាមម្តងទៀត។' : 'Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_outlined,
                size: 52,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 14),
              Text(
                _title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _detail,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(isKm ? 'ព្យាយាមម្តងទៀត' : 'Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ព្រមានថា backend កំពុងផ្ញើទិន្នន័យសាកល្បង (`source: "fallback"`)។
class FallbackDataBanner extends StatelessWidget {
  final bool isKm;

  const FallbackDataBanner({super.key, required this.isKm});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF3F2D0B) : const Color(0xFFFFF7E6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF8A5A00) : const Color(0xFFF0C36D),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: Color(0xFFB45309)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isKm
                  ? 'កំពុងបង្ហាញទិន្នន័យសាកល្បង — មិនមែនទិន្នន័យពិតពី MongoDB ទេ'
                  : 'Showing sample data — not live MongoDB data',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: Color(0xFF92400E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
