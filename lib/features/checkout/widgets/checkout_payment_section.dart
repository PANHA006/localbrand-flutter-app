import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';
import '../../settings/data/payment_method_models.dart';

class CheckoutPaymentSection extends StatelessWidget {
  const CheckoutPaymentSection({
    super.key,
    required this.selected,
    required this.usingSavedCard,
    required this.savedCards,
    required this.selectedCard,
    required this.isKm,
    required this.onSelectMethod,
    required this.onSelectCard,
    required this.onManageCards,
  });

  final PaymentMethod selected;
  final bool usingSavedCard;
  final List<SavedCard> savedCards;
  final SavedCard? selectedCard;
  final bool isKm;
  final ValueChanged<PaymentMethod> onSelectMethod;
  final ValueChanged<SavedCard> onSelectCard;
  final VoidCallback onManageCards;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _PaymentCard(
                title: 'KHQR',
                subtitle: isKm ? 'ស្កេនបានគ្រប់ធនាគារ' : 'Scan any bank app',
                badgeText: 'KHQR',
                badgeColor: const Color(0xFFBE123C),
                selected: !usingSavedCard && selected == PaymentMethod.khqr,
                onTap: () => onSelectMethod(PaymentMethod.khqr),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PaymentCard(
                title: 'ABA Bank',
                subtitle: 'ABA Mobile / PAY',
                badgeText: 'ABA',
                badgeColor: const Color(0xFF1E4E68),
                selected: !usingSavedCard && selected == PaymentMethod.aba,
                onTap: () => onSelectMethod(PaymentMethod.aba),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _PaymentCard(
                title: 'ACLEDA',
                subtitle: 'ACLEDA Mobile',
                badgeText: 'A',
                badgeColor: const Color(0xFF1E293B),
                badgeTextColor: const Color(0xFFFACC15),
                selected: !usingSavedCard && selected == PaymentMethod.acleda,
                onTap: () => onSelectMethod(PaymentMethod.acleda),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PaymentCard(
                title: 'COD',
                subtitle: isKm ? 'ទូទាត់ពេលទទួល' : 'Cash on Delivery',
                icon: Icons.payments_outlined,
                badgeColor: const Color(0xFFECFDF5),
                badgeTextColor: const Color(0xFF16A34A),
                selected: !usingSavedCard && selected == PaymentMethod.cod,
                onTap: () => onSelectMethod(PaymentMethod.cod),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (savedCards.isNotEmpty && selectedCard != null)
          _SavedCardSelectorTile(
            card: selectedCard!,
            cardsCount: savedCards.length,
            selected: usingSavedCard,
            isKm: isKm,
            onTapTile: () => onSelectCard(selectedCard!),
            onTapChangeCard: () => _showCardPickerSheet(context),
          )
        else
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFBFDBFE)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: onManageCards,
            icon: const Icon(
              Icons.add_card_rounded,
              size: 18,
              color: Color(0xFF2563EB),
            ),
            label: Text(
              isKm
                  ? '+ ភ្ជាប់កាត Visa / ធនាគារថ្មី'
                  : '+ Link Visa / Bank Card',
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }

  void _showCardPickerSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isKm
                              ? 'ជ្រើសរើសកាត Visa / ធនាគារ'
                              : 'Select Visa / Bank Card',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          isKm
                              ? 'កាតដែលបានភ្ជាប់ក្នុងគណនី BlueCart របស់អ្នក'
                              : 'Cards linked to your BlueCart account',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: Colors.black87,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      isKm ? 'បិទ' : 'Close',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...savedCards.map((card) {
                final isCurrent = usingSavedCard && selectedCard?.id == card.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isCurrent ? const Color(0xFFF5F8FF) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isCurrent
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: ListTile(
                    onTap: () {
                      onSelectCard(card);
                      Navigator.pop(ctx);
                    },
                    leading: Container(
                      width: 42,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        card.network.label.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    title: Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '•••• ${card.last4} · ${card.bankName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        if (card.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isKm ? 'លំនាំដើម' : 'Default',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(
                      '${card.holderName} • Exp ${card.expiry}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    trailing: Icon(
                      isCurrent
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isCurrent
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  onManageCards();
                },
                icon: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: Color(0xFF2563EB),
                ),
                label: Text(
                  isKm
                      ? 'ភ្ជាប់កាត Visa / ធនាគារថ្មី'
                      : 'Link New Visa / Bank Card',
                  style: const TextStyle(
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedCardSelectorTile extends StatelessWidget {
  const _SavedCardSelectorTile({
    required this.card,
    required this.cardsCount,
    required this.selected,
    required this.isKm,
    required this.onTapTile,
    required this.onTapChangeCard,
  });

  final SavedCard card;
  final int cardsCount;
  final bool selected;
  final bool isKm;
  final VoidCallback onTapTile;
  final VoidCallback onTapChangeCard;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapTile,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5F8FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${card.network.label.toUpperCase()}\nCARD',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${card.network.label} •••• ${card.last4}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      if (card.isDefault)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isKm ? 'លំនាំដើម' : 'Default',
                            style: const TextStyle(
                              color: Color(0xFF2563EB),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    '${card.bankName} • Exp ${card.expiry}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: onTapChangeCard,
              child: Text(
                isKm ? 'ប្តូរកាត ($cardsCount)' : 'Switch ($cardsCount)',
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected
                  ? const Color(0xFF2563EB)
                  : const Color(0xFFCBD5E1),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.title,
    required this.subtitle,
    this.badgeText,
    this.icon,
    required this.badgeColor,
    this.badgeTextColor = Colors.white,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String? badgeText;
  final IconData? icon;
  final Color badgeColor;
  final Color badgeTextColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5F8FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: icon != null
                  ? Icon(icon, size: 18, color: badgeTextColor)
                  : Text(
                      badgeText ?? '',
                      style: TextStyle(
                        color: badgeTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: selected
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                size: 18,
                color: Color(0xFF2563EB),
              ),
          ],
        ),
      ),
    );
  }
}
