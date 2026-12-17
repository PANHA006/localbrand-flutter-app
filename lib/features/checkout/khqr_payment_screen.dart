import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/cambodia_data.dart';
import '../../core/providers/app_providers.dart';
import '../orders/pending_payment_store.dart';
import '../products/product_repository.dart';
import 'checkout_service.dart';
import 'payment_models.dart';
import 'widgets/khqr_status_line.dart';
import 'widgets/khqr_success_sheet.dart';
import 'widgets/khqr_ticket_card.dart';

/// អេក្រង់បង់ប្រាក់ KHQR ពេញលេញ។
///
/// - បង្ហាញ QR ពី `qrDataUrl` (backend បង្កើតរួច)
/// - Poll `POST /api/payments/khqr/check` រៀងរាល់ ៣ វិនាទី (Bakong quota)
/// - ឈប់ poll ពេល app ចេញពី foreground ឬផុតកំណត់
class KhqrPaymentScreen extends ConsumerStatefulWidget {
  final KhqrPaymentArgs args;

  const KhqrPaymentScreen({super.key, required this.args});

  @override
  ConsumerState<KhqrPaymentScreen> createState() => _KhqrPaymentScreenState();
}

class _KhqrPaymentScreenState extends ConsumerState<KhqrPaymentScreen>
    with WidgetsBindingObserver {
  late KhqrPayload _khqr;

  Timer? _pollTimer;
  Timer? _tickTimer;

  PaymentCheckState? _state;
  String? _message;
  bool _checking = false;
  bool _stopped = false;
  bool _cancelling = false;
  bool _regenerating = false;
  bool _successSheetShown = false;
  int _errorCount = 0;

  String get _orderNumber => widget.args.orderNumber;

  @override
  void initState() {
    super.initState();
    _khqr = widget.args.khqr;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _start();
    } else {
      _stopTimers();
    }
  }

  void _start() {
    if (!mounted) return;
    _stopped = false;
    _startTick();
    _startPoll();
    // ពិនិត្យភ្លាមមួយដង (ករណីបង់រួចមុនពេលបើកអេក្រង់)
    unawaited(_poll());
  }

  void _startTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_khqr.isExpired) _stopTimers();
    });
  }

  void _startPoll() {
    _pollTimer?.cancel();
    // គ្មាន auto verify → មិនត្រូវ poll ទេ (ខ្ជះខ្ជាយ quota)
    if (!_khqr.autoVerifyEnabled || !_khqr.configured) return;
    _pollTimer = Timer.periodic(AppConfig.khqrPollInterval, (_) => _poll());
  }

  void _stopTimers() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _poll() async {
    if (_checking || _stopped || !mounted) return;
    if (!_khqr.autoVerifyEnabled || !_khqr.configured) return;

    _checking = true;
    try {
      final result = await ref
          .read(checkoutServiceProvider)
          .checkPayment(_orderNumber);
      if (!mounted) return;

      if (result.isPaid) {
        _stopTimers();
        setState(() {
          _state = PaymentCheckState.paid;
          _message = null;
        });
        _onPaid();
        return;
      }

      if (result.state == PaymentCheckState.expired) {
        _stopTimers();
        setState(() {
          _state = PaymentCheckState.expired;
          _message = result.message;
        });
        return;
      }

      if (result.state == PaymentCheckState.needsManual) {
        _stopTimers();
        setState(() {
          _state = PaymentCheckState.needsManual;
          _message = result.message;
        });
        return;
      }

      if (result.state == PaymentCheckState.error) {
        _errorCount += 1;
        setState(() => _message = result.message);
        // បើបរាជ័យច្រើនដង → ឈប់ ហើយឲ្យអ្នកប្រើចុចពិនិត្យដោយដៃ
        if (_errorCount >= 5) {
          _stopTimers();
          setState(() => _state = PaymentCheckState.error);
        }
        return;
      }

      _errorCount = 0;
      if (_state != PaymentCheckState.pending) {
        setState(() => _state = PaymentCheckState.pending);
      }
    } catch (error) {
      if (!mounted) return;
      _errorCount += 1;
      setState(() {
        _message = error is ApiException ? error.message : error.toString();
      });
    } finally {
      _checking = false;
    }
  }

  void _onPaid() {
    ref.read(cartProvider.notifier).clear();
    ref.read(pendingPaymentProvider.notifier).remove(_orderNumber);
    // stock បានថយចុះនៅ server → ទាញកាតាឡុកថ្មី
    ref.invalidate(catalogProvider);
    if (!mounted || _successSheetShown) return;
    _successSheetShown = true;
    final isKm = ref.read(langProvider) == 'km';
    final currencyMode = ref.read(currencyModeProvider);
    final formattedAmount =
        _khqr.amountFormatted ?? formatPrice(widget.args.total, currencyMode);
    final merchantName = _khqr.merchantName ?? 'LOCALBRAND SHOP';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showKhqrSuccessSheet(
        context: context,
        merchantName: merchantName,
        orderNumber: _orderNumber,
        formattedAmount: formattedAmount,
        isKm: isKm,
        onTrackOrder: () => context.go('/orders'),
      );
    });
  }

  Future<void> _checkNow() async {
    _errorCount = 0;
    setState(() => _state = null);
    await _poll();
    if (!mounted) return;
    if (_state == null) {
      setState(() => _state = PaymentCheckState.pending);
    }
  }

  Future<void> _regenerate() async {
    setState(() => _regenerating = true);
    try {
      final payload = await ref
          .read(checkoutServiceProvider)
          .generateQr(_orderNumber, regenerate: true);
      if (!mounted) return;
      setState(() {
        _khqr = payload;
        _state = null;
        _message = null;
        _errorCount = 0;
      });
      _start();
    } catch (error) {
      if (!mounted) return;
      final api = error is ApiException ? error : null;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(api?.message ?? error.toString())));
    } finally {
      if (mounted) setState(() => _regenerating = false);
    }
  }

  Future<void> _cancel() async {
    final isKm = ref.read(langProvider) == 'km';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isKm ? 'បោះបង់ការបង់ប្រាក់?' : 'Cancel payment?'),
        content: Text(
          isKm
              ? 'ការកុម្ម៉ង់ #$_orderNumber នឹងត្រូវលុប ហើយទំនិញនឹងមិនត្រូវកាត់ពីស្តុកទេ។'
              : 'Order #$_orderNumber will be removed and stock will not be deducted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isKm ? 'រក្សាទុក' : 'Keep'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isKm ? 'បោះបង់' : 'Cancel'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    _stopTimers();
    try {
      await ref.read(checkoutServiceProvider).cancelPayment(_orderNumber);
      ref.read(pendingPaymentProvider.notifier).remove(_orderNumber);
      if (!mounted) return;
      context.go('/orders');
    } catch (error) {
      if (!mounted) return;
      final api = error is ApiException ? error : null;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(api?.message ?? error.toString())));
      setState(() => _cancelling = false);
      _startPoll();
    }
  }

  Uint8List? _qrBytes() {
    final data = _khqr.qrDataUrl;
    if (data == null || data.isEmpty) return null;
    final comma = data.indexOf(',');
    final encoded = comma >= 0 ? data.substring(comma + 1) : data;
    try {
      return base64Decode(encoded);
    } catch (_) {
      return null;
    }
  }

  String _formatRemaining(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double _progressValue() {
    if (_khqr.expiresAt == null) return 1.0;
    const totalSeconds = 15 * 60;
    final remaining = _khqr.timeRemaining.inSeconds.clamp(0, totalSeconds);
    return remaining / totalSeconds;
  }

  void _launchBankHint(String bankName, bool isKm) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          isKm
              ? 'សូមបើក $bankName App រួចស្កេន ឬផ្ទុករូបភាព QR ខាងលើ'
              : 'Open $bankName app and scan or upload the saved QR image',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final currencyMode = ref.watch(currencyModeProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isPaid = _state == PaymentCheckState.paid;
    final isExpired = _khqr.isExpired || _state == PaymentCheckState.expired;
    final needsManual = _state == PaymentCheckState.needsManual;
    final notConfigured = !_khqr.configured;
    final qrBytes = _qrBytes();
    final isKhr = (_khqr.currency ?? '').toUpperCase() == 'KHR';
    final totalUsd = (!isKhr && _khqr.amount != null)
        ? _khqr.amount!
        : widget.args.total;
    final totalKhr = (isKhr && _khqr.amount != null)
        ? _khqr.amount!
        : totalUsd * 4100;
    final merchantName = _khqr.merchantName ?? 'LOCALBRAND SHOP';
    final currencyCode = (_khqr.currency ?? 'USD').toUpperCase();

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0B1220)
          : const Color(0xFFF6F8FC),
      body: SafeArea(
        child: Column(
          children: [
            // --- Clean 72px Header ---
            Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Material(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFF1F5F9),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _cancelling ? null : () => context.go('/orders'),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(Icons.close, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isKm ? 'បង់ប្រាក់តាម KHQR' : 'KHQR Payment',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Instant Bakong & Bank Transfer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF93C5FD)
                                : const Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: isDark
                          ? const Color(0xFF60A5FA)
                          : const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        KhqrTicketCard(
                          merchantName: merchantName,
                          orderNumber: _orderNumber,
                          currencyCode: currencyCode,
                          totalUsd: totalUsd,
                          totalKhr: totalKhr.round(),
                          amountFormatted:
                              _khqr.amountFormatted ??
                              formatPrice(widget.args.total, currencyMode),
                          qrBytes: qrBytes,
                          qrString: _khqr.qrString,
                          isPaid: isPaid,
                          isExpired: isExpired,
                          notConfigured: notConfigured,
                          isKm: isKm,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 14),

                        // --- Status & Countdown Card ---
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF0F172A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Column(
                            children: [
                              if (isPaid)
                                KhqrStatusLine(
                                  icon: Icons.check_circle,
                                  color: const Color(0xFF16A34A),
                                  text: isKm
                                      ? 'ការបង់ប្រាក់បានជោគជ័យ'
                                      : 'Payment received',
                                )
                              else if (notConfigured)
                                KhqrStatusLine(
                                  icon: Icons.warning_amber_rounded,
                                  color: const Color(0xFFB45309),
                                  text: isKm
                                      ? 'KHQR មិនអាចប្រើបាន'
                                      : 'KHQR unavailable',
                                )
                              else if (needsManual)
                                KhqrStatusLine(
                                  icon: Icons.support_agent,
                                  color: const Color(0xFFB45309),
                                  text: isKm
                                      ? 'សូមផ្ញើរូបបង្រ្កាប់ការបង់ប្រាក់ទៅ Telegram ដើម្បីឲ្យ admin បញ្ជាក់'
                                      : 'Send your payment slip on Telegram for manual confirmation',
                                )
                              else if (isExpired)
                                KhqrStatusLine(
                                  icon: Icons.timer_off_outlined,
                                  color: theme.colorScheme.error,
                                  text: isKm
                                      ? 'QR ផុតកំណត់ហើយ'
                                      : 'QR code expired',
                                )
                              else if (!_khqr.autoVerifyEnabled)
                                KhqrStatusLine(
                                  icon: Icons.hourglass_bottom,
                                  color: const Color(0xFFB45309),
                                  text: isKm
                                      ? 'រង់ចាំ admin បញ្ជាក់ការបង់ប្រាក់'
                                      : 'Waiting for admin confirmation',
                                )
                              else
                                KhqrStatusLine(
                                  icon: Icons.hourglass_top,
                                  color: const Color(0xFF2563EB),
                                  text: isKm
                                      ? 'កំពុងរង់ចាំការបង់ប្រាក់...'
                                      : 'Waiting for payment...',
                                  trailing: _khqr.expiresAt == null
                                      ? null
                                      : _formatRemaining(_khqr.timeRemaining),
                                ),
                              if (!isPaid &&
                                  !isExpired &&
                                  !notConfigured &&
                                  _khqr.expiresAt != null) ...[
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: _progressValue(),
                                    minHeight: 6,
                                    backgroundColor: isDark
                                        ? const Color(0xFF1E293B)
                                        : const Color(0xFFE2E8F0),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Color(0xFF2563EB),
                                        ),
                                  ),
                                ),
                              ],
                              if (_message != null && !isPaid) ...[
                                const SizedBox(height: 10),
                                Text(
                                  _message!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // --- Bank App Quick-Launch Grid ---
                        if (!isPaid && !notConfigured) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF0F172A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isKm
                                      ? 'បើកកម្មវិធីធនាគារដើម្បីបង់ប្រាក់'
                                      : 'Open banking app to pay',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    for (final bank in const [
                                      ('ABA', Color(0xFF005F86)),
                                      ('ACLEDA', Color(0xFF1B3B6F)),
                                      ('Wing', Color(0xFF84BD00)),
                                      ('Bakong', Color(0xFFE11D48)),
                                    ])
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            onTap: () =>
                                                _launchBankHint(bank.$1, isKm),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 10,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? const Color(0xFF1E293B)
                                                    : const Color(0xFFF8FAFC),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: isDark
                                                      ? const Color(0xFF334155)
                                                      : const Color(0xFFE2E8F0),
                                                ),
                                              ),
                                              child: Column(
                                                children: [
                                                  Container(
                                                    width: 28,
                                                    height: 28,
                                                    decoration: BoxDecoration(
                                                      color: bank.$2,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    alignment: Alignment.center,
                                                    child: Text(
                                                      bank.$1[0],
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    bank.$1,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        if (isPaid) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => context.go('/orders'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                isKm ? 'មើលការកុម្ម៉ង់' : 'View my orders',
                              ),
                            ),
                          ),
                        ] else ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _checking ? null : _checkNow,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: _checking
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.refresh, size: 18),
                              label: Text(
                                isKm
                                    ? 'ខ្ញុំបានបង់រួច — ពិនិត្យឥឡូវ'
                                    : 'I have paid — check now',
                              ),
                            ),
                          ),
                          if (isExpired) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _regenerating ? null : _regenerate,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.qr_code_2, size: 18),
                                label: Text(
                                  isKm ? 'បង្កើត QR ថ្មី' : 'Generate new QR',
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: _cancelling ? null : _cancel,
                            child: Text(
                              _cancelling
                                  ? (isKm ? 'កំពុងបោះបង់...' : 'Cancelling...')
                                  : (isKm
                                        ? 'បោះបង់ការបង់ប្រាក់'
                                        : 'Cancel payment'),
                              style: TextStyle(
                                color: theme.colorScheme.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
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
