import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import 'controllers/vouchers_controller.dart';
import 'data/voucher_models.dart';
import 'widgets/voucher_ticket_card.dart';

enum _VoucherTab { all, active, freeShipping, history }

class VouchersScreen extends ConsumerStatefulWidget {
  const VouchersScreen({super.key});

  @override
  ConsumerState<VouchersScreen> createState() => _VouchersScreenState();
}

class _VouchersScreenState extends ConsumerState<VouchersScreen> {
  final _codeCtrl = TextEditingController();
  final _codeFocus = FocusNode();
  _VoucherTab _tab = _VoucherTab.all;

  @override
  void dispose() {
    _codeCtrl.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  List<VoucherModel> _filter(List<VoucherModel> all) {
    return all.where((v) {
      return switch (_tab) {
        _VoucherTab.all => true,
        _VoucherTab.active => v.isUsable,
        _VoucherTab.freeShipping =>
          v.type == VoucherType.freeShipping && v.isUsable,
        _VoucherTab.history =>
          v.status == VoucherStatus.used || v.status == VoucherStatus.expired,
      };
    }).toList();
  }

  Future<void> _redeem(bool isKm) async {
    final raw = _codeCtrl.text.trim();
    if (raw.isEmpty) return;
    final added = await ref.read(vouchersProvider.notifier).redeemCode(raw);
    if (!mounted) return;
    if (added) {
      _codeCtrl.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? (isKm
                    ? 'បានរក្សាទុកគូប៉ុង ${raw.toUpperCase()}!'
                    : 'Saved voucher ${raw.toUpperCase()}!')
              : (isKm
                    ? 'កូដ ${raw.toUpperCase()} មានរួចហើយ'
                    : 'Code ${raw.toUpperCase()} is already in your wallet'),
        ),
      ),
    );
  }

  void _openDetailsSheet(VoucherModel v, bool isKm) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isKm ? v.titleKm : v.titleEn,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              '${v.code} • ${v.expiryLabel}',
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isKm ? 'លក្ខខណ្ឌនៃការប្រើប្រាស់៖' : 'Terms & Conditions:',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              v.termsKm,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: v.code));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('បានចម្លង ${v.code}')));
              },
              child: Text(
                isKm ? 'ចម្លងកូដ ${v.code}' : 'Copy ${v.code}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final vouchers = ref.watch(vouchersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);

    final activeCount = vouchers.where((v) => v.isUsable).length;
    final historyCount = vouchers.where((v) => !v.isUsable).length;
    final filtered = _filter(vouchers);
    final vipClaimed = vouchers.any((v) => v.code == 'BLUEVIP8');

    return Scaffold(
      backgroundColor: pageBg,
      appBar: SubPageAppBar(
        title: isKm ? 'គូប៉ុងបញ្ចុះតម្លៃ' : 'My Vouchers',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFFFFBEB),
                foregroundColor: const Color(0xFFD97706),
              ),
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _codeFocus.requestFocus(),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _VoucherFilterPill(
                  label: isKm
                      ? 'ទាំងអស់ (${vouchers.length})'
                      : 'All (${vouchers.length})',
                  selected: _tab == _VoucherTab.all,
                  onTap: () => setState(() => _tab = _VoucherTab.all),
                ),
                const SizedBox(width: 8),
                _VoucherFilterPill(
                  label: isKm
                      ? 'អាចប្រើបាន ($activeCount)'
                      : 'Active ($activeCount)',
                  selected: _tab == _VoucherTab.active,
                  onTap: () => setState(() => _tab = _VoucherTab.active),
                ),
                const SizedBox(width: 8),
                _VoucherFilterPill(
                  label: isKm ? 'ដឹកជញ្ជូនឥតគិតថ្លៃ' : 'Free Shipping',
                  selected: _tab == _VoucherTab.freeShipping,
                  onTap: () => setState(() => _tab = _VoucherTab.freeShipping),
                ),
                const SizedBox(width: 8),
                _VoucherFilterPill(
                  label: isKm
                      ? 'ប្រវត្តិ ($historyCount)'
                      : 'History ($historyCount)',
                  selected: _tab == _VoucherTab.history,
                  onTap: () => setState(() => _tab = _VoucherTab.history),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Redeem Code Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.confirmation_num_outlined,
                      size: 18,
                      color: Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isKm
                            ? 'បញ្ចូលកូដដើម្បីទទួលគូប៉ុងថ្មី'
                            : 'Enter code to claim voucher',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Text(
                      isKm ? 'សាកល្បង: LOCAL20' : 'Try: LOCAL20',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeCtrl,
                        focusNode: _codeFocus,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: isKm
                              ? 'វាយកូដគូប៉ុង (ឧ. LOCAL20, VIP50)...'
                              : 'Enter code (e.g. LOCAL20, VIP50)...',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: borderColor),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _redeem(isKm),
                      child: Text(
                        isKm ? 'រក្សាទុក' : 'Save',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Blue+ VIP Gift Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFACC15),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          'Blue+ VIP Gift',
                          style: TextStyle(
                            color: Color(0xFF0F172A),
                            fontWeight: FontWeight.w800,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isKm
                            ? 'គូប៉ុងពិសេសសម្រាប់សមាជិក Blue+'
                            : 'Exclusive Blue+ Member Bonus',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isKm
                            ? 'ទទួលបានការបញ្ចុះតម្លៃ \$8.00 សម្រាប់ការទិញលើស \$45'
                            : 'Get \$8.00 off orders above \$45.00',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: vipClaimed
                      ? null
                      : () async {
                          final ok = await ref
                              .read(vouchersProvider.notifier)
                              .claimBluePlusVip();
                          if (ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isKm
                                      ? 'បានទទួលគូប៉ុង BLUEVIP8 (\$8.00 OFF)!'
                                      : 'Claimed BLUEVIP8 (\$8.00 OFF)!',
                                ),
                              ),
                            );
                          }
                        },
                  child: Text(
                    vipClaimed
                        ? (isKm ? 'បានទទួល' : 'Claimed')
                        : (isKm ? 'ទទួលយក' : 'Claim'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Voucher Ticket List
          for (final v in filtered) ...[
            VoucherTicketCard(
              voucher: v,
              isKm: isKm,
              onTapDetails: () => _openDetailsSheet(v, isKm),
              onCopyCode: () {
                Clipboard.setData(ClipboardData(text: v.code));
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('បានចម្លង ${v.code}')));
              },
              onUseNow: () {
                ref.read(cartProvider.notifier).applyCoupon(v.code);
                Clipboard.setData(ClipboardData(text: v.code));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isKm
                          ? 'កំពុងប្រើកូដ ${v.code} ក្នុងកន្ត្រក'
                          : 'Using ${v.code} in Cart',
                    ),
                  ),
                );
                context.go('/cart');
              },
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _VoucherFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _VoucherFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF2563EB)
              : (isDark ? const Color(0xFF0F1C38) : Colors.white),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? const Color(0xFF2563EB)
                : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
