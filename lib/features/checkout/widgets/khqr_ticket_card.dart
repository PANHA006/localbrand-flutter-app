import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/cambodia_data.dart';

/// កាត KHQR Ticket រចនាបថ Bakong (ក្បាលក្រហម, តម្លៃដិត, បន្ទាត់ដាច់ៗ, និងស៊ុម QR)។
class KhqrTicketCard extends StatelessWidget {
  final String merchantName;
  final String orderNumber;
  final String currencyCode;
  final double totalUsd;
  final int totalKhr;
  final String? amountFormatted;
  final Uint8List? qrBytes;
  final String? qrString;
  final bool isPaid;
  final bool isExpired;
  final bool notConfigured;
  final bool isKm;
  final bool isDark;

  const KhqrTicketCard({
    super.key,
    required this.merchantName,
    required this.orderNumber,
    required this.currencyCode,
    required this.totalUsd,
    required this.totalKhr,
    this.amountFormatted,
    required this.qrBytes,
    this.qrString,
    required this.isPaid,
    required this.isExpired,
    required this.notConfigured,
    required this.isKm,
    required this.isDark,
  });

  static const Color _khqrRed = Color(0xFFB91C1C);
  static const Color _royalBlue = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final pageBg = isDark ? const Color(0xFF070D19) : const Color(0xFFF4F7FC);
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    final mutedColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    final formattedUsd = amountFormatted ?? '\$${totalUsd.toStringAsFixed(2)}';
    final formattedKhr = formatPrice(totalUsd, CurrencyDisplayMode.khr);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Bakong KHQR Red Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [_khqrRed, Color(0xFF991B1B)]),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  child: const Text(
                    'KHQR',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Member of Bakong',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    currencyCode.toUpperCase() == 'KHR'
                        ? 'KHR (៛)'
                        : 'USD (\$)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Merchant + Amount + Copyable Order Chip
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _royalBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: _royalBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        merchantName,
                        style: const TextStyle(
                          color: _royalBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isKm ? 'ចំនួនទឹកប្រាក់ត្រូវបង់' : 'Amount Due',
                  style: TextStyle(
                    fontSize: 12,
                    color: mutedColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formattedUsd,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      '≈ $formattedKhr',
                      style: TextStyle(
                        fontSize: 12,
                        color: mutedColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: orderNumber));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isKm
                                  ? 'បានចម្លងលេខកូដ #$orderNumber!'
                                  : 'Copied #$orderNumber!',
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '#$orderNumber',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: mutedColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Perforated Divider
          SizedBox(
            height: 20,
            child: Row(
              children: [
                Transform.translate(
                  offset: const Offset(-10, 0),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: pageBg,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, constraints) {
                      final count = (constraints.maxWidth / 9).floor();
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          count,
                          (_) => Container(
                            width: 5,
                            height: 1.5,
                            color: borderColor,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Transform.translate(
                  offset: const Offset(10, 0),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: pageBg,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // QR Stage + Corner Brackets
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: Column(
              children: [
                Container(
                  width: 230,
                  height: 230,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _royalBlue.withValues(alpha: 0.28),
                      width: 2,
                    ),
                  ),
                  child: isPaid
                      ? const Center(
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 88,
                            color: Color(0xFF10B981),
                          ),
                        )
                      : (qrBytes != null && !isExpired)
                      ? Image.memory(
                          qrBytes!,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        )
                      : Center(
                          child: Text(
                            notConfigured
                                ? (isKm
                                      ? 'KHQR មិនទាន់កំណត់នៅ backend ទេ។'
                                      : 'KHQR is not configured yet.')
                                : isExpired
                                ? (isKm ? 'QR ផុតកំណត់ហើយ' : 'QR code expired')
                                : (isKm ? 'មិនមានរូប QR' : 'No QR image'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: mutedColor, fontSize: 12),
                          ),
                        ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        foregroundColor: _royalBlue,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isKm
                                  ? 'រួចរាល់សម្រាប់ស្កេន ឬថតអេក្រង់ QR!'
                                  : 'QR ready to scan or save!',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: Text(
                        isKm ? 'រក្សាទុករូបភាព QR (Save QR)' : 'Save QR Image',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    if (qrString != null && qrString!.isNotEmpty)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: qrString!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isKm
                                    ? 'បានចម្លងលេខកូដ KHQR!'
                                    : 'Copied KHQR code!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: Text(
                          isKm ? 'ចម្លងលេខកូដ' : 'Copy Code',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
