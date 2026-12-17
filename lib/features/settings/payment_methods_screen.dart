import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/app_providers.dart';
import '../../core/widgets/sub_page_app_bar.dart';
import 'controllers/payment_methods_controller.dart';
import 'data/payment_method_models.dart';
import 'widgets/card_form_screen.dart';
import 'widgets/virtual_bank_card.dart';

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isKm = ref.watch(langProvider) == 'km';
    final state = ref.watch(paymentMethodsProvider);
    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;
    final borderColor = theme.colorScheme.outline;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: SubPageAppBar(
        title: isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Methods',
        actions: [
          IconButton(
            onPressed: () => _openCardForm(context),
            icon: const Icon(Icons.add_rounded, color: _royalBlue),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'កាតធនាគារដែលបានភ្ជាប់ (VISA / CARDS)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                ),
              ),
              TextButton(
                onPressed: () => _openCardForm(context),
                child: const Text(
                  '+ បន្ថែមកាត',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _royalBlue,
                  ),
                ),
              ),
            ],
          ),
          if (state.cards.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.credit_card_outlined,
                    size: 42,
                    color: _royalBlue,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isKm
                        ? 'មិនទាន់មានកាត Visa ឬធនាគារទេ'
                        : 'No saved Visa or bank cards',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isKm
                        ? 'ភ្ជាប់កាតឥឡូវនេះ ដើម្បីទូទាត់ប្រាក់បានលឿនជាងមុន'
                        : 'Link a card now for faster checkout',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...state.cards.map(
              (card) => _SavedCardContainer(
                card: card,
                onSetDefault: () => ref
                    .read(paymentMethodsProvider.notifier)
                    .setDefaultCard(card.id),
                onEdit: () => _openCardForm(context, existing: card),
                onDelete: () => _confirmDelete(context, ref, card),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            isKm ? 'គណនីធនាគារ & KHQR' : 'Bank Accounts & KHQR',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _BankAccountTile(
                  badgeText: 'KHQR',
                  badgeColor: const Color(0xFFBE123C),
                  title: 'KHQR គ្រប់ធនាគារ',
                  subtitle: 'ស្កេនទូទាត់ដោយស្វ័យប្រវត្តិ',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'រួចរាល់',
                      style: TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                _BankAccountTile(
                  badgeText: 'ABA',
                  badgeColor: const Color(0xFF1E4E68),
                  title: 'ABA Bank / ABA PAY',
                  subtitle: state.abaLinked
                      ? 'បានភ្ជាប់គណនីរួច'
                      : 'មិនទាន់ភ្ជាប់គណនី',
                  trailing: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: state.abaLinked
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFF8FAFC),
                    ),
                    onPressed: () => ref
                        .read(paymentMethodsProvider.notifier)
                        .toggleAbaLinked(),
                    child: Text(
                      state.abaLinked ? 'បានភ្ជាប់' : 'ភ្ជាប់ឥឡូវ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: state.abaLinked ? _royalBlue : Colors.black87,
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                _BankAccountTile(
                  badgeText: 'A',
                  badgeColor: const Color(0xFF1E293B),
                  badgeTextColor: const Color(0xFFFACC15),
                  title: 'ACLEDA Mobile',
                  subtitle: state.acledaLinked
                      ? 'បានភ្ជាប់គណនីរួច'
                      : 'មិនទាន់ភ្ជាប់គណនី',
                  trailing: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: state.acledaLinked
                          ? const Color(0xFFEFF6FF)
                          : const Color(0xFFF8FAFC),
                    ),
                    onPressed: () => ref
                        .read(paymentMethodsProvider.notifier)
                        .toggleAcledaLinked(),
                    child: Text(
                      state.acledaLinked ? 'បានភ្ជាប់' : 'ភ្ជាប់ឥឡូវ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: state.acledaLinked ? _royalBlue : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_outline_rounded, color: _royalBlue, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'សុវត្ថិភាព PCI-DSS Level 1: លេខកូដ CVV មិនត្រូវបានរក្សាទុកក្នុងកម្មវិធីឡើយ។',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1E40AF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: cardColor,
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: SafeArea(
          top: false,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _royalBlue,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => _openCardForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'ភ្ជាប់កាត Visa / ធនាគារថ្មី (Add Card)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }

  void _openCardForm(BuildContext context, {SavedCard? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardFormScreen(existing: existing),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, SavedCard card) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('លុបកាត?'),
        content: Text(
          'តើអ្នកពិតជាចង់លុបកាត ${card.bankName} •••• ${card.last4} ឬ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('បោះបង់'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            onPressed: () {
              ref.read(paymentMethodsProvider.notifier).deleteCard(card.id);
              Navigator.pop(ctx);
            },
            child: const Text('លុប'),
          ),
        ],
      ),
    );
  }
}

class _SavedCardContainer extends StatelessWidget {
  const _SavedCardContainer({
    required this.card,
    required this.onSetDefault,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedCard card;
  final VoidCallback onSetDefault;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: card.isDefault
              ? const Color(0xFF93C5FD)
              : theme.colorScheme.outline,
        ),
      ),
      child: Column(
        children: [
          VirtualBankCard(
            bankName: card.bankName,
            network: card.network,
            cardNumberDisplay: '••••  ••••  ••••  ${card.last4}',
            holderName: card.holderName,
            expiry: card.expiry,
            nickname: card.nickname,
            styleIndex: card.styleIndex,
            isDefault: card.isDefault,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: card.isDefault
                    ? const Row(
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Color(0xFF16A34A),
                          ),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'កាតសម្រាប់ទូទាត់លំនាំដើម',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Color(0xFF16A34A),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      )
                    : GestureDetector(
                        onTap: onSetDefault,
                        child: const Text(
                          'កំណត់ជាលំនាំដើម',
                          style: TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: onEdit,
                child: const Text('កែប្រែ', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: onDelete,
                child: const Text('លុប', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BankAccountTile extends StatelessWidget {
  const _BankAccountTile({
    required this.badgeText,
    required this.badgeColor,
    this.badgeTextColor = Colors.white,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String badgeText;
  final Color badgeColor;
  final Color badgeTextColor;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          badgeText,
          style: TextStyle(
            color: badgeTextColor,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: trailing,
    );
  }
}
