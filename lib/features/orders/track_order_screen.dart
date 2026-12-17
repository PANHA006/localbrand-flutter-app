import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/constants/cambodia_data.dart';
import '../../core/providers/app_providers.dart';
import 'order_repository.dart';

/// តាមដានការកុម្ម៉ង់ដោយលេខ (សាធារណៈ — មិនត្រូវការ login)។
/// ប្រើ `GET /api/orders/track/:orderNumber`។
class TrackOrderScreen extends ConsumerStatefulWidget {
  const TrackOrderScreen({super.key});

  @override
  ConsumerState<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends ConsumerState<TrackOrderScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _tracking;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _controller.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _tracking = null;
    });

    try {
      final tracking = await ref.read(orderRepositoryProvider).trackOrder(code);
      if (!mounted) return;
      setState(() => _tracking = tracking);
    } catch (error) {
      if (!mounted) return;
      final isKm = ref.read(langProvider) == 'km';
      final api = error is ApiException ? error : null;
      setState(() {
        _error = api != null && api.isNotFound
            ? (isKm
                  ? 'រកមិនឃើញការកុម្ម៉ង់នេះទេ។ សូមពិនិត្យលេខម្តងទៀត។'
                  : 'Order not found. Please check the number again.')
            : (api?.message ?? error.toString());
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _statusLabel(String status, bool isKm) {
    switch (status) {
      case 'Processing':
        return isKm ? 'កំពុងរៀបចំ' : 'Processing';
      case 'Confirmed':
        return isKm ? 'បានបញ្ជាក់' : 'Confirmed';
      case 'Shipped':
        return isKm ? 'កំពុងដឹកជញ្ជូន' : 'Shipped';
      case 'Delivered':
        return isKm ? 'បានប្រគល់ជូន' : 'Delivered';
      case 'Cancelled':
        return isKm ? 'បានបោះបង់' : 'Cancelled';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKm = ref.watch(langProvider) == 'km';
    final currencyMode = ref.watch(currencyModeProvider);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isKm ? 'តាមដានការកុម្ម៉ង់' : 'Track your order',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isKm
                    ? 'បញ្ចូលលេខកុម្ម៉ង់ (ឧ. VET-KH123456) ដើម្បីមើលស្ថានភាព។'
                    : 'Enter your order number (e.g. VET-KH123456) to see its status.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) => _loading ? null : _submit(),
                      decoration: InputDecoration(
                        labelText: isKm ? 'លេខកុម្ម៉ង់' : 'Order number',
                        hintText: 'VET-KH123456',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isKm ? 'ស្វែងរក' : 'Track'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_tracking != null)
                _TrackingCard(
                  tracking: _tracking!,
                  isKm: isKm,
                  currencyMode: currencyMode,
                  statusLabel: _statusLabel(
                    _tracking!['status']?.toString() ?? '',
                    isKm,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackingCard extends StatelessWidget {
  final Map<String, dynamic> tracking;
  final bool isKm;
  final CurrencyDisplayMode currencyMode;
  final String statusLabel;

  const _TrackingCard({
    required this.tracking,
    required this.isKm,
    required this.currencyMode,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orderNumber = tracking['orderNumber']?.toString() ?? '';
    final paymentMethod = tracking['paymentMethod']?.toString() ?? '';
    final paymentStatus = tracking['paymentStatus']?.toString() ?? '';
    final carrier = tracking['shippingCarrier']?.toString() ?? '';
    final province = tracking['selectedProvince']?.toString() ?? '';
    final district = tracking['customerDistrict']?.toString() ?? '';
    final phone = tracking['customerPhoneMasked']?.toString() ?? '';
    final total = (tracking['total'] as num?)?.toDouble() ?? 0;
    final itemsCount = (tracking['itemsCount'] as num?)?.toInt() ?? 0;
    final createdAt = DateTime.tryParse(
      tracking['createdAt']?.toString() ?? '',
    );

    final paid = paymentStatus == 'Paid';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#$orderNumber',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: paid
                        ? const Color(0xFF16A34A).withValues(alpha: 0.12)
                        : const Color(0xFFB45309).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    paid
                        ? (isKm ? 'បានបង់ប្រាក់' : 'Paid')
                        : (isKm ? 'មិនទាន់បង់' : 'Unpaid'),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: paid
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Row(label: isKm ? 'ស្ថានភាព' : 'Status', value: statusLabel),
            _Row(
              label: isKm ? 'វិធីបង់ប្រាក់' : 'Payment',
              value: paymentMethod,
            ),
            _Row(
              label: isKm ? 'ក្រុមហ៊ុនដឹកជញ្ជូន' : 'Carrier',
              value: carrier,
            ),
            _Row(
              label: isKm ? 'គោលដៅ' : 'Destination',
              value: [
                province,
                district,
              ].where((e) => e.isNotEmpty).join(' · '),
            ),
            if (phone.isNotEmpty)
              _Row(label: isKm ? 'ទូរស័ព្ទ' : 'Phone', value: phone),
            _Row(label: isKm ? 'ទំនិញ' : 'Items', value: '$itemsCount'),
            _Row(
              label: isKm ? 'សរុប' : 'Total',
              value: formatPrice(total, currencyMode),
              bold: true,
            ),
            if (createdAt != null)
              _Row(
                label: isKm ? 'កាលបរិច្ឆេទ' : 'Placed',
                value:
                    '${createdAt.day.toString().padLeft(2, '0')}/'
                    '${createdAt.month.toString().padLeft(2, '0')}/'
                    '${createdAt.year}',
              ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
