import 'package:material_ui/material_ui.dart';

import '../data/notification_models.dart';

/// កាតបង្ហាញការជូនដំណឹងនីមួយៗជាមួយពណ៌តាមប្រភេទ និងប៊ូតុងសកម្មភាព។
class NotificationCard extends StatelessWidget {
  final AppNotificationModel item;
  final bool isKm;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onActionTap;
  final VoidCallback onDismiss;

  const NotificationCard({
    super.key,
    required this.item,
    required this.isKm,
    required this.isDark,
    required this.onTap,
    required this.onActionTap,
    required this.onDismiss,
  });

  IconData _iconFor(NotificationCategory cat) {
    switch (cat) {
      case NotificationCategory.orders:
        return item.id.contains('khqr')
            ? Icons.check_circle_outline_rounded
            : Icons.inventory_2_outlined;
      case NotificationCategory.promos:
        return Icons.confirmation_number_outlined;
      case NotificationCategory.wishlist:
        return Icons.favorite_border_rounded;
      case NotificationCategory.security:
        return Icons.verified_user_outlined;
      case NotificationCategory.rewards:
        return Icons.star_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(item.colorHex);
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final borderColor = item.isRead
        ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0))
        : accent.withValues(alpha: 0.35);
    final mutedText = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.isRead
                          ? accent.withValues(alpha: 0.1)
                          : accent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _iconFor(item.category),
                      color: item.isRead ? accent : Colors.white,
                      size: 22,
                    ),
                  ),
                  if (!item.isRead)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF43F5E),
                          shape: BoxShape.circle,
                          border: Border.all(color: cardBg, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isKm ? item.badgeKm : item.badgeEn,
                            style: TextStyle(
                              color: accent,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isKm ? item.timeLabelKm : item.timeLabelEn,
                          style: TextStyle(
                            fontSize: 11,
                            color: mutedText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: onDismiss,
                          borderRadius: BorderRadius.circular(99),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isKm ? item.titleKm : item.titleEn,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isKm ? item.bodyKm : item.bodyEn,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: mutedText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (item.copyCode != null)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: accent,
                          backgroundColor: accent.withValues(alpha: 0.08),
                          side: BorderSide(
                            color: accent.withValues(alpha: 0.3),
                          ),
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onActionTap,
                        icon: const Icon(Icons.copy_rounded, size: 14),
                        label: Text(
                          isKm ? item.ctaLabelKm : item.ctaLabelEn,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: onActionTap,
                        child: Text(
                          isKm ? item.ctaLabelKm : item.ctaLabelEn,
                          style: const TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
