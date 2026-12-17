import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/app_providers.dart';
import '../../settings/controllers/vouchers_controller.dart';
import '../../settings/data/voucher_models.dart';

void showCartVouchersSheet({
  required BuildContext context,
  required WidgetRef ref,
  required bool isKm,
  required ValueChanged<String> onApplyCode,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => Consumer(
      builder: (ctx, sheetRef, _) {
        final vouchersList = sheetRef.watch(vouchersProvider);
        final cartState = sheetRef.watch(cartProvider);
        final usableVouchers = vouchersList.where((v) => v.isUsable).toList();
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final cardBg = isDark ? const Color(0xFF13203B) : Colors.white;
        final borderColor = isDark
            ? const Color(0xFF1E293B)
            : const Color(0xFFE2E8F0);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isKm
                            ? 'ប័ណ្ណបញ្ចុះតម្លៃដែលមាន (${usableVouchers.length})'
                            : 'Available Vouchers (${usableVouchers.length})',
                        style: Theme.of(ctx).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/settings/vouchers');
                      },
                      icon: const Icon(
                        Icons.confirmation_number_outlined,
                        size: 16,
                      ),
                      label: Text(isKm ? 'កាបូបគូប៉ុង' : 'My Vouchers'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (usableVouchers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        isKm
                            ? 'មិនទាន់មានគូប៉ុងដែលអាចប្រើបានទេ'
                            : 'No usable vouchers available',
                        style: TextStyle(
                          color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  ...usableVouchers.map(
                    (v) => _CartVoucherOptionTile(
                      voucher: v,
                      isKm: isKm,
                      subtotal: cartState.subtotal,
                      isApplied:
                          cartState.appliedVoucher?.toUpperCase() ==
                          v.code.toUpperCase(),
                      cardBg: cardBg,
                      borderColor: borderColor,
                      onSelect: () {
                        onApplyCode(v.code);
                        sheetRef
                            .read(cartProvider.notifier)
                            .applyCoupon(v.code);
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _CartVoucherOptionTile extends StatelessWidget {
  final VoucherModel voucher;
  final bool isKm;
  final double subtotal;
  final bool isApplied;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onSelect;

  const _CartVoucherOptionTile({
    required this.voucher,
    required this.isKm,
    required this.subtotal,
    required this.isApplied,
    required this.cardBg,
    required this.borderColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Color(voucher.colorHex);
    final meetsMinSpend = subtotal >= voucher.minSpendUsd;
    final missingAmount = (voucher.minSpendUsd - subtotal).clamp(
      0.0,
      double.infinity,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isApplied ? accent : borderColor,
          width: isApplied ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  voucher.discountBadge,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                Text(
                  voucher.subBadge,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm ? voucher.titleKm : voucher.titleEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isKm ? voucher.descKm : voucher.descEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isKm
                      ? 'ទិញចាប់ពី \$${voucher.minSpendUsd.toStringAsFixed(0)} • ${voucher.expiryLabel}'
                      : 'Min. \$${voucher.minSpendUsd.toStringAsFixed(0)} • ${voucher.expiryLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: meetsMinSpend ? accent : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isApplied)
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onPressed: null,
              child: Text(isKm ? 'កំពុងប្រើ' : 'Applied'),
            )
          else if (meetsMinSpend)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onPressed: onSelect,
              child: Text(
                voucher.code,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            )
          else
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
              onPressed: null,
              child: Text(
                isKm
                    ? '+\$${missingAmount.toStringAsFixed(0)}'
                    : '+\$${missingAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 11.5),
              ),
            ),
        ],
      ),
    );
  }
}
