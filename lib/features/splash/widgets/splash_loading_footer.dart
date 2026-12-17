import 'package:material_ui/material_ui.dart';

/// ផ្នែកខាងក្រោមនៃ Splash Screen៖ Progress Bar, ស្ថានភាព Render Warmup, ប៊ូតុង Skip/Retry និង SSL Footer។
class SplashLoadingFooter extends StatelessWidget {
  final double progress;
  final String statusTitle;
  final String statusSubtitle;
  final bool isKm;
  final bool isDark;
  final bool hasError;
  final bool canSkip;
  final VoidCallback onSkip;
  final VoidCallback onRetry;

  const SplashLoadingFooter({
    super.key,
    required this.progress,
    required this.statusTitle,
    required this.statusSubtitle,
    required this.isKm,
    required this.isDark,
    required this.hasError,
    required this.canSkip,
    required this.onSkip,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progress.clamp(0.0, 1.0) * 100).round();
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- Status Title + Percentage ---
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        statusTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: hasError
                              ? Theme.of(context).colorScheme.error
                              : (isDark
                                    ? Colors.white
                                    : const Color(0xFF0F172A)),
                        ),
                      ),
                    ),
                    if (!hasError) ...[
                      const SizedBox(width: 6),
                      const _AnimatedDots(),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: hasError
                      ? Theme.of(context).colorScheme.error
                      : const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // --- Gradient Progress Bar ---
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 6,
              width: double.infinity,
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        colors: hasError
                            ? const [Color(0xFFEF4444), Color(0xFFF97316)]
                            : const [Color(0xFF2563EB), Color(0xFF7C3AED)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // --- Sub-status + Skip / Retry ---
          Row(
            children: [
              Expanded(
                child: Text(
                  statusSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: mutedColor,
                  ),
                ),
              ),
              if (hasError) ...[
                TextButton(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    isKm ? 'ព្យាយាមម្តងទៀត' : 'Retry',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
              if (canSkip)
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    hasError
                        ? (isKm ? 'បន្តចូលកម្មវិធី →' : 'Continue →')
                        : (isKm ? 'រំលង →' : 'Skip →'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // --- Security & Version Footer ---
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: Color(0xFF10B981),
              ),
              const SizedBox(width: 6),
              Text(
                'Secure Shopping • 256-bit SSL',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'localbrand. E-Commerce App • v1.0.0',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: mutedColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedDots extends StatelessWidget {
  const _AnimatedDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (index) => Container(
          width: 4,
          height: 4,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF2563EB)
                .withValues(alpha: 0.45 + index * 0.2),
          ),
        ),
      ),
    );
  }
}
