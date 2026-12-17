import 'package:material_ui/material_ui.dart';

/// បដាបង្ហាញពិន្ទុសុវត្ថិភាពគណនីនៅផ្នែកខាងលើនៃទំព័រសុវត្ថិភាព។
class SecurityScoreBanner extends StatelessWidget {
  final int score;
  final bool twoFactorEnabled;
  final bool faceIdEnabled;

  const SecurityScoreBanner({
    super.key,
    required this.score,
    required this.twoFactorEnabled,
    required this.faceIdEnabled,
  });

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _royalBlue.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      score >= 80
                          ? 'សុវត្ថិភាពគណនី៖ ល្អប្រសើរ'
                          : 'សុវត្ថិភាពគណនី៖ មធ្យម',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '$score%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  twoFactorEnabled && faceIdEnabled
                      ? 'ការផ្ទៀងផ្ទាត់ 2FA និង Face ID កំពុងការពារគណនីរបស់អ្នក។'
                      : 'បើកដំណើរការ 2FA និង Face ID ដើម្បីបង្កើនសុវត្ថិភាពគណនី។',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
