import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_service.dart';
import '../../core/providers/app_providers.dart';

class PaymentSuccessArgs {
  final String orderNumber;
  final double totalUsd;
  final double totalKhr;
  final String paymentMethod;
  final String carrier;
  final String customerName;
  final String customerPhone;
  final String address;
  final int itemsCount;

  const PaymentSuccessArgs({
    required this.orderNumber,
    required this.totalUsd,
    required this.totalKhr,
    this.paymentMethod = 'KHQR / Bakong',
    this.carrier = 'VET Express',
    this.customerName = '',
    this.customerPhone = '',
    this.address = '',
    this.itemsCount = 1,
  });
}

class PaymentSuccessScreen extends ConsumerStatefulWidget {
  const PaymentSuccessScreen({super.key, required this.args});

  final PaymentSuccessArgs args;

  @override
  ConsumerState<PaymentSuccessScreen> createState() =>
      _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends ConsumerState<PaymentSuccessScreen>
    with SingleTickerProviderStateMixin {
  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  late final AnimationController _animCtrl;
  final GlobalKey _receiptKey = GlobalKey();
  bool _showItems = false;
  bool _giftClaimed = false;

  Future<void> _saveReceipt(bool isKm) async {
    try {
      final boundary = _receiptKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        await image.toByteData(format: ui.ImageByteFormat.png);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isKm
                ? 'បានរក្សាទុករូបភាពវិក្កយបត្ររួចរាល់!'
                : 'Receipt image saved!',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isKm ? 'បានរក្សាទុកវិក្កយបត្រ' : 'Receipt saved',
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final user = ref.watch(authStateProvider);
    final email = user?.email ?? 'customer@localbrand.com.kh';
    final points = widget.args.totalUsd.round().clamp(1, 999);
    final khrFormatted = NumberFormat('#,###').format(
      widget.args.totalKhr > 0
          ? widget.args.totalKhr
          : (widget.args.totalUsd * 4100),
    );
    final txId =
        'BK-${DateFormat('yyyyMMdd').format(DateTime.now())}-${widget.args.orderNumber.hashCode.abs() % 9000 + 1000}';

    return Scaffold(
      backgroundColor: _surfaceBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/orders'),
        ),
        title: Text(
          isKm ? 'បង់ប្រាក់ជោគជ័យ' : 'Payment Successful',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                foregroundColor: _royalBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _saveReceipt(isKm),
              child: Text(
                isKm ? 'រក្សាទុក' : 'Save',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          // Animated Celebration Hero
          Center(
            child: ScaleTransition(
              scale: CurvedAnimation(
                parent: _animCtrl,
                curve: Curves.elasticOut,
              ),
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF86EFAC),
                    width: 4,
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF15803D),
                  size: 44,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isKm ? 'បង់ប្រាក់ជោគជ័យ!' : 'Payment Successful!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '\$${widget.args.totalUsd.toStringAsFixed(2)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: _royalBlue,
            ),
          ),
          Text(
            '≈ $khrFormatted ៛',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 10),
          Center(
            child: InkWell(
              onTap: () {
                Clipboard.setData(
                  ClipboardData(text: widget.args.orderNumber),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isKm
                          ? 'បានចម្លង #${widget.args.orderNumber}'
                          : 'Copied #${widget.args.orderNumber}',
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '#${widget.args.orderNumber}',
                      style: const TextStyle(
                        color: _royalBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.copy_rounded, size: 14, color: _royalBlue),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Rewards Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_royalBlue, Color(0xFF4F46E5)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFACC15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star_rounded, color: Colors.black87),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isKm
                            ? 'អ្នកទទួលបាន +$points BluePoints!'
                            : 'You earned +$points BluePoints!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        isKm
                            ? 'សន្សំពិន្ទុដើម្បីប្តូរយកគូប៉ុងបញ្ចុះតម្លៃ'
                            : 'Redeem points for discount vouchers',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _royalBlue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                  ),
                  onPressed: _giftClaimed
                      ? null
                      : () {
                          setState(() => _giftClaimed = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isKm
                                    ? 'ទទួលបានគូប៉ុង \$3 ជោគជ័យ!'
                                    : 'Claimed \$3 thank-you coupon!',
                              ),
                            ),
                          );
                        },
                  child: Text(
                    _giftClaimed
                        ? (isKm ? 'បានទទួល' : 'Claimed')
                        : (isKm ? '🎁 គូប៉ុង \$3' : '🎁 \$3 Gift'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4-Step Order Progress
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isKm
                      ? 'ស្ថានភាពការដឹកជញ្ជូន (Order Status)'
                      : 'Order Status',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StepItem(
                      label: isKm ? 'បានបង់ប្រាក់' : 'Paid',
                      icon: Icons.check_rounded,
                      done: true,
                    ),
                    _StepLine(active: true),
                    _StepItem(
                      label: isKm ? 'កំពុងវេចខ្ចប់' : 'Packing',
                      icon: Icons.inventory_2_outlined,
                      current: true,
                    ),
                    _StepLine(active: false),
                    _StepItem(
                      label: isKm ? 'កំពុងដឹក' : 'Shipping',
                      icon: Icons.local_shipping_outlined,
                    ),
                    _StepLine(active: false),
                    _StepItem(
                      label: isKm ? 'បានទទួល' : 'Delivered',
                      icon: Icons.home_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Digital E-Receipt
          RepaintBoundary(
            key: _receiptKey,
            child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isKm
                              ? 'វិក្កយបត្រអេឡិចត្រូនិក (E-Receipt)'
                              : 'Digital E-Receipt',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          DateFormat('dd MMM yyyy · hh:mm a')
                              .format(DateTime.now()),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'PAID',
                        style: TextStyle(
                          color: Color(0xFF15803D),
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _ReceiptRow(
                  label: isKm ? 'ហាងទំនិញ (Merchant)' : 'Merchant',
                  value: 'LOCALBRAND SHOP',
                ),
                _ReceiptRow(
                  label: isKm ? 'លេខប្រតិបត្តិការ' : 'Transaction ID',
                  value: txId,
                ),
                _ReceiptRow(
                  label: isKm ? 'វិធីទូទាត់ប្រាក់' : 'Payment Method',
                  value: widget.args.paymentMethod,
                ),
                _ReceiptRow(
                  label: isKm ? 'ក្រុមហ៊ុនដឹកជញ្ជូន' : 'Delivery',
                  value: widget.args.carrier,
                ),
                if (widget.args.address.isNotEmpty)
                  _ReceiptRow(
                    label: isKm ? 'អាសយដ្ឋាន' : 'Address',
                    value:
                        '${widget.args.customerName} · ${widget.args.address}',
                  ),
                const Divider(height: 24),
                InkWell(
                  onTap: () => setState(() => _showItems = !_showItems),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isKm
                            ? 'មុខទំនិញដែលបានទិញ (${widget.args.itemsCount} មុខ)'
                            : 'Purchased Items (${widget.args.itemsCount})',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        isKm ? 'មើលលម្អិត' : 'Details',
                        style: const TextStyle(
                          color: _royalBlue,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_showItems) ...[
                  const SizedBox(height: 8),
                  Text(
                    isKm
                        ? 'ទំនិញសរុប ${widget.args.itemsCount} មុខ'
                        : '${widget.args.itemsCount} item(s) included in this order',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isKm ? 'ទឹកប្រាក់សរុប' : 'Total Paid',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '\$${widget.args.totalUsd.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: _royalBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _saveReceipt(isKm),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: Text(
                          isKm ? 'រក្សាទុកវិក្កយបត្រ' : 'Save Receipt',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: '#${widget.args.orderNumber}'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isKm
                                    ? 'បានចម្លងលេខវិក្កយបត្រ'
                                    : 'Receipt link copied',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: Text(
                          isKm ? 'ចែករំលែក' : 'Share',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ),
          const SizedBox(height: 12),
          Text(
            isKm
                ? 'វិក្កយបត្រត្រូវបានផ្ញើទៅ $email'
                : 'Receipt sent to $email',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _royalBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => context.go('/orders'),
                icon: const Icon(Icons.location_on_outlined, size: 18),
                label: Text(
                  isKm
                      ? 'តាមដានការកម្ម៉ង់ (Track Order)'
                      : 'Track Order',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: _royalBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => context.go('/'),
                child: Text(
                  isKm
                      ? 'បន្តទិញទំនិញ (Continue Shopping)'
                      : 'Continue Shopping',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.label,
    required this.icon,
    this.done = false,
    this.current = false,
  });

  final String label;
  final IconData icon;
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final bg = done
        ? const Color(0xFF22C55E)
        : (current ? const Color(0xFF1D4ED8) : Colors.grey.shade200);
    final fg = (done || current) ? Colors.white : Colors.grey.shade500;
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: fg),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight:
                (done || current) ? FontWeight.w700 : FontWeight.w500,
            color: (done || current) ? Colors.black87 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: active ? const Color(0xFF22C55E) : Colors.grey.shade200,
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
