import 'package:material_ui/material_ui.dart';

import '../data/voucher_models.dart';

class VoucherTicketCard extends StatelessWidget {
  final VoucherModel voucher;
  final bool isKm;
  final VoidCallback onTapDetails;
  final VoidCallback onCopyCode;
  final VoidCallback onUseNow;

  const VoucherTicketCard({
    super.key,
    required this.voucher,
    required this.isKm,
    required this.onTapDetails,
    required this.onCopyCode,
    required this.onUseNow,
  });

  (String, Color, Color) _statusBadge() {
    return switch (voucher.status) {
      VoucherStatus.active => (
        isKm ? 'អាចប្រើបាន' : 'Active',
        const Color(0xFFDCFCE7),
        const Color(0xFF15803D),
      ),
      VoucherStatus.expiringSoon => (
        isKm ? 'ជិតផុតកំណត់' : 'Expiring Soon',
        const Color(0xFFF3E8FF),
        const Color(0xFF7C3AED),
      ),
      VoucherStatus.used => (
        isKm ? 'បានប្រើរួច' : 'Used',
        const Color(0xFFF1F5F9),
        const Color(0xFF64748B),
      ),
      VoucherStatus.expired => (
        isKm ? 'ផុតកំណត់' : 'Expired',
        const Color(0xFFF1F5F9),
        const Color(0xFF64748B),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isUsable = voucher.isUsable;
    final stubBase = isUsable
        ? Color(voucher.colorHex)
        : const Color(0xFF94A3B8);
    final stubEnd = isUsable
        ? Color.lerp(stubBase, const Color(0xFF0F172A), 0.16)!
        : const Color(0xFFCBD5E1);
    final (badgeText, badgeBg, badgeFg) = _statusBadge();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTapDetails,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left colored stub
                    Container(
                      width: 98,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [stubBase, stubEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            voucher.discountBadge,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            voucher.subBadge,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'localbrand.',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Right ticket details
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    badgeText,
                                    style: TextStyle(
                                      color: badgeFg,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  isKm
                                      ? 'ទិញចាប់ពី \$${voucher.minSpendUsd.toStringAsFixed(2)}'
                                      : 'Min. \$${voucher.minSpendUsd.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isKm ? voucher.titleKm : voucher.titleEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                                color: isUsable
                                    ? null
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isKm ? voucher.descKm : voucher.descEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        voucher.expiryLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        voucher.code,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                          color: isUsable
                                              ? const Color(0xFF2563EB)
                                              : const Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isUsable) ...[
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: const Size(0, 30),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      side: BorderSide(color: borderColor),
                                      shape: const StadiumBorder(),
                                    ),
                                    onPressed: onCopyCode,
                                    child: Text(
                                      isKm ? 'ចម្លងកូដ' : 'Copy',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF2563EB),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: const Size(0, 30),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                    onPressed: onUseNow,
                                    child: Text(
                                      isKm ? 'ប្រើឥឡូវ' : 'Use Now',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ] else
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      badgeText,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Perforated side cutouts along stub seam
            Positioned(
              left: 91,
              top: -7,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: pageBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor),
                ),
              ),
            ),
            Positioned(
              left: 91,
              bottom: -7,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: pageBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
