import 'package:material_ui/material_ui.dart';

/// ផ្នែកកណ្តាលនៃ Splash Screen៖ រូបសញ្ញា `localbrand.`, ផ្លាកទីតាំង, ពាក្យស្លោក និង Feature Pills។
class SplashBrandHero extends StatelessWidget {
  final bool isKm;
  final bool isDark;

  const SplashBrandHero({super.key, required this.isKm, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- 1. Double-ring Emblem + Gold Star Badge ---
        SizedBox(
          width: 112,
          height: 112,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : Colors.white.withValues(alpha: 0.9),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFE2E8F0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
              ),
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2563EB),
                      Color(0xFF4F46E5),
                      Color(0xFF7C3AED),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFACC15),
                    border: Border.all(
                      color: isDark ? const Color(0xFF070D19) : Colors.white,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: Color(0xFF0F172A),
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // --- 2. Wordmark: localbrand. ---
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'local',
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const TextSpan(
                text: 'brand',
                style: TextStyle(color: Color(0xFF2563EB)),
              ),
              const TextSpan(
                text: '.',
                style: TextStyle(color: Color(0xFFF59E0B)),
              ),
            ],
          ),
          style: theme.textTheme.headlineLarge?.copyWith(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),

        // --- 3. Location Pill ---
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFDBEAFE),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'Khmer Streetwear • ភ្នំពេញ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? const Color(0xFF93C5FD)
                      : const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // --- 4. Tagline ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            isKm
                ? 'ស្ទីលសម្លៀកបំពាក់ទាន់សម័យ ដឹកជញ្ជូនរហ័សទូទាំងប្រទេស'
                : 'Modern streetwear with fast nationwide delivery',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: mutedColor,
            ),
          ),
        ),
        const SizedBox(height: 20),

        // --- 5. Feature Pills ---
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _FeaturePill(
              dotColor: const Color(0xFFE11D48),
              label: 'KHQR Instant',
              isDark: isDark,
            ),
            _FeaturePill(
              dotColor: const Color(0xFF10B981),
              label: 'VET & J&T',
              isDark: isDark,
            ),
            _FeaturePill(
              dotColor: const Color(0xFFF59E0B),
              label: 'Blue+ Rewards',
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final Color dotColor;
  final String label;
  final bool isDark;

  const _FeaturePill({
    required this.dotColor,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}
