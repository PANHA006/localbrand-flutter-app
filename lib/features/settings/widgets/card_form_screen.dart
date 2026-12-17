import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/providers/app_providers.dart';
import '../controllers/payment_methods_controller.dart';
import '../data/payment_method_models.dart';
import 'virtual_bank_card.dart';

class CardFormScreen extends ConsumerStatefulWidget {
  const CardFormScreen({super.key, this.existing});

  final SavedCard? existing;

  @override
  ConsumerState<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends ConsumerState<CardFormScreen> {
  static const Color _royalBlue = Color(0xFF2563EB);

  final _numberCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _nicknameCtrl = TextEditingController();

  CardNetwork _network = CardNetwork.visa;
  String _bank = kIssuingBanks.first;
  int _styleIndex = 0;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _network = e.network;
      _bank = kIssuingBanks.contains(e.bankName)
          ? e.bankName
          : kIssuingBanks.first;
      _holderCtrl.text = e.holderName;
      _expiryCtrl.text = e.expiry;
      _nicknameCtrl.text = e.nickname;
      _styleIndex = e.styleIndex;
    } else {
      final profile = ref.read(customerProfileProvider);
      final user = ref.read(authStateProvider);
      _holderCtrl.text =
          (profile.name.isNotEmpty ? profile.name : (user?.displayName ?? ''))
              .toUpperCase();
    }
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _holderCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _nicknameCtrl.dispose();
    super.dispose();
  }

  String get _digits => _numberCtrl.text.replaceAll(RegExp(r'\D'), '');

  String get _previewNumber {
    final d = _digits;
    if (d.isEmpty) {
      if (widget.existing != null) {
        return '•••• •••• •••• ${widget.existing!.last4}';
      }
      return '•••• •••• •••• ••••';
    }
    final padded = d.padRight(16, '•');
    return '${padded.substring(0, 4)} ${padded.substring(4, 8)} '
        '${padded.substring(8, 12)} ${padded.substring(12, 16)}';
  }

  void _onNumberChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final clamped = digits.length > 16 ? digits.substring(0, 16) : digits;
    final formatted = _formatCardDigits(clamped);

    if (formatted != raw) {
      _numberCtrl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    setState(() {
      if (clamped.isNotEmpty) {
        _network = CardNetwork.detectFromDigits(clamped);
      }
    });
  }

  String _formatCardDigits(String digits) {
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  void _onExpiryChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final clamped = digits.length > 4 ? digits.substring(0, 4) : digits;
    final formatted = clamped.length > 2
        ? '${clamped.substring(0, 2)}/${clamped.substring(2)}'
        : clamped;
    if (formatted != raw) {
      _expiryCtrl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    setState(() {});
  }

  Future<void> _save() async {
    final isEdit = widget.existing != null;
    final digits = _digits;

    if (!isEdit && digits.length != 16) {
      _showError('សូមបញ្ចូលលេខកាត ១៦ ខ្ទង់ឱ្យបានត្រឹមត្រូវ');
      return;
    }
    if (isEdit && digits.isNotEmpty && digits.length != 16) {
      _showError('លេខកាតថ្មីត្រូវតែមាន ១៦ ខ្ទង់');
      return;
    }
    if (_holderCtrl.text.trim().isEmpty) {
      _showError('សូមបញ្ចូល ឈ្មោះលើកាត');
      return;
    }

    final exp = _expiryCtrl.text.trim();
    if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(exp)) {
      _showError('សូមបញ្ចូលថ្ងៃផុតកំណត់ជាទម្រង់ MM/YY (ឧ. 09/28)');
      return;
    }

    final cvv = _cvvCtrl.text.trim();
    if (!isEdit && (cvv.length < 3 || cvv.length > 4)) {
      _showError('សូមបញ្ចូលលេខកូដ CVV / CVC (៣–៤ ខ្ទង់)');
      return;
    }

    // Security: never store CVV or full 16-digit PAN; store only last4.
    final last4 = digits.length == 16
        ? digits.substring(12)
        : (widget.existing?.last4 ?? '0000');

    final card = SavedCard(
      id:
          widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      network: _network,
      bankName: _bank,
      last4: last4,
      holderName: _holderCtrl.text.trim().toUpperCase(),
      expiry: exp,
      nickname: _nicknameCtrl.text.trim(),
      styleIndex: _styleIndex,
      isDefault: widget.existing?.isDefault ?? false,
    );

    await ref.read(paymentMethodsProvider.notifier).saveCard(card);
    if (!mounted) return;
    context.pop();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final isKm = ref.watch(langProvider) == 'km';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.colorScheme.surface;
    final borderColor = theme.colorScheme.outline;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: cardColor,
        surfaceTintColor: cardColor,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.pop(),
        ),
        title: Text(
          isEdit
              ? (isKm ? 'កែប្រែព័ត៌មានកាត' : 'Edit Card Details')
              : (isKm ? 'ភ្ជាប់កាត Visa ថ្មី' : 'Link New Card'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          VirtualBankCard(
            bankName: _bank,
            network: _network,
            cardNumberDisplay: _previewNumber,
            holderName: _holderCtrl.text,
            expiry: _expiryCtrl.text,
            nickname: _nicknameCtrl.text,
            styleIndex: _styleIndex,
            showChip: true,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm ? 'ប្រភេទកាត (Card Network)' : 'Card Network',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: CardNetwork.values.map((net) {
                    final selected = _network == net;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: net == CardNetwork.unionPay ? 0 : 8,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _network = net),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? _royalBlue : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? _royalBlue
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              net.label,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                const Text(
                  'ធនាគារចេញកាត (Issuing Bank)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: kIssuingBanks.map((bank) {
                      final selected = _bank == bank;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(bank),
                          selected: selected,
                          selectedColor: const Color(0xFFEFF6FF),
                          side: BorderSide(
                            color: selected ? _royalBlue : Colors.grey.shade300,
                          ),
                          labelStyle: TextStyle(
                            color: selected ? _royalBlue : Colors.black87,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() => _bank = bank),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _numberCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: _onNumberChanged,
                  decoration: InputDecoration(
                    labelText: isEdit
                        ? 'លេខកាត ១៦ ខ្ទង់ (ទុកទទេដើម្បីរក្សាលេខចាស់)'
                        : 'លេខកាត ១៦ ខ្ទង់ (Card Number) *',
                    hintText: isEdit
                        ? '•••• •••• •••• ${widget.existing!.last4}'
                        : '4242 8810 9921 4242',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _holderCtrl,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'ឈ្មោះលើកាត (Cardholder Name) *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _expiryCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: _onExpiryChanged,
                        decoration: const InputDecoration(
                          labelText: 'ថ្ងៃផុតកំណត់ (MM/YY) *',
                          hintText: '09/28',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _cvvCtrl,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'លេខកូដ CVV / CVC *',
                          hintText: '•••',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nicknameCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'ឈ្មោះសម្គាល់កាត (ស្រេចចិត្ត)',
                    hintText: 'ឧ. កាតផ្ទាល់ខ្លួន, កាតសម្រាប់ទិញទំនិញ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'ពណ៌កាត (Card Style)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(kCardGradients.length, (index) {
                    final selected = _styleIndex == index;
                    final color = kCardGradients[index].first;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => setState(() => _styleIndex = index),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(color: Colors.white, width: 2)
                                : null,
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.45),
                                      blurRadius: 0,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : null,
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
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
          child: Row(
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFF1F5F9),
                  foregroundColor: theme.colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => context.pop(),
                child: const Text(
                  'បោះបង់',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _royalBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _save,
                  child: const Text(
                    'រក្សាទុកកាត (Save Card)',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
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
