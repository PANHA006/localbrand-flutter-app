import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/constants/cambodia_data.dart';
import '../../../core/providers/app_providers.dart';
import '../controllers/addresses_controller.dart';
import '../data/cambodia_geo_repository.dart';
import '../data/geo_location_model.dart';
import '../data/stored_address.dart';
import 'delivery_carrier_tile.dart';

class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.existing});

  final StoredAddress? existing;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  static const Color _royalBlue = Color(0xFF1D4ED8);
  static const Color _surfaceBg = Color(0xFFF8FAFC);

  final _labelCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();

  String _province = cambodiaProvinces.first;
  String _district = '';
  String _commune = '';
  String _village = '';
  String _carrier = 'VET Express';
  bool _isDefault = false;

  List<GeoLocationItem> _provinces = const [];
  List<GeoLocationItem> _districts = const [];
  List<GeoLocationItem> _communes = const [];
  List<GeoLocationItem> _villages = const [];

  GeoLocationItem? _selectedProvince;
  GeoLocationItem? _selectedDistrict;
  GeoLocationItem? _selectedCommune;

  bool _loadingDistricts = false;
  bool _loadingCommunes = false;
  bool _loadingVillages = false;
  String? _geoError;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _labelCtrl.text = e.label;
      _nameCtrl.text = e.recipientName;
      _phoneCtrl.text = e.phone;
      _province = e.province;
      _district = e.district;
      _commune = e.commune;
      _village = e.village;
      _streetCtrl.text = e.streetAddress;
      _carrier = kDeliveryCarriers.any((c) => c.name == e.carrier)
          ? e.carrier
          : kDeliveryCarriers.first.name;
      _isDefault = e.isDefault;
    } else {
      final profile = ref.read(customerProfileProvider);
      final user = ref.read(authStateProvider);
      _nameCtrl.text = profile.name.isNotEmpty
          ? profile.name
          : (user?.displayName ?? '');
      _phoneCtrl.text = profile.phone;
    }
    _initProvinces();
  }

  GeoLocationItem? _matchByLabel(List<GeoLocationItem> items, String label) {
    final target = label.trim().toLowerCase();
    if (target.isEmpty) return null;
    for (final item in items) {
      if (item.displayLabel.toLowerCase() == target) return item;
    }
    for (final item in items) {
      final en = item.nameEn.toLowerCase();
      final km = item.nameKm.toLowerCase();
      if ((en.isNotEmpty && target.contains(en)) ||
          (km.isNotEmpty && target.contains(km))) {
        return item;
      }
    }
    return null;
  }

  Future<void> _initProvinces() async {
    final items = await ref
        .read(cambodiaGeoRepositoryProvider)
        .fetchProvinces();
    if (!mounted) return;
    final matched = _matchByLabel(items, _province);
    setState(() {
      _provinces = items;
      _selectedProvince = matched;
    });
    if (matched != null) {
      await _loadDistricts(matched.code, preserveSelection: true);
    }
  }

  Future<void> _loadDistricts(
    String provinceCode, {
    bool preserveSelection = false,
  }) async {
    setState(() {
      _loadingDistricts = true;
      _geoError = null;
    });
    try {
      final items = await ref
          .read(cambodiaGeoRepositoryProvider)
          .fetchDistricts(provinceCode);
      if (!mounted) return;
      final matched = preserveSelection
          ? _matchByLabel(items, _district)
          : null;
      setState(() {
        _districts = items;
        _selectedDistrict = matched;
        _loadingDistricts = false;
      });
      if (matched != null) {
        await _loadCommunes(matched.code, preserveSelection: true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingDistricts = false;
        _geoError = 'មិនអាចទាញបញ្ជី ខណ្ឌ / ស្រុក បានទេ។ សូមពិនិត្យអ៊ីនធឺណិត។';
      });
    }
  }

  Future<void> _loadCommunes(
    String districtCode, {
    bool preserveSelection = false,
  }) async {
    setState(() {
      _loadingCommunes = true;
      _geoError = null;
    });
    try {
      final items = await ref
          .read(cambodiaGeoRepositoryProvider)
          .fetchCommunes(districtCode);
      if (!mounted) return;
      final matched = preserveSelection ? _matchByLabel(items, _commune) : null;
      setState(() {
        _communes = items;
        _selectedCommune = matched;
        _loadingCommunes = false;
      });
      if (matched != null) {
        await _loadVillages(matched.code);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingCommunes = false;
        _geoError = 'មិនអាចទាញបញ្ជី ឃុំ / សង្កាត់ បានទេ។ សូមពិនិត្យអ៊ីនធឺណិត។';
      });
    }
  }

  Future<void> _loadVillages(String communeCode) async {
    setState(() {
      _loadingVillages = true;
      _geoError = null;
    });
    try {
      final items = await ref
          .read(cambodiaGeoRepositoryProvider)
          .fetchVillages(communeCode);
      if (!mounted) return;
      setState(() {
        _villages = items;
        _loadingVillages = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingVillages = false;
        _geoError = 'មិនអាចទាញបញ្ជី ភូមិ បានទេ។ សូមពិនិត្យអ៊ីនធឺណិត។';
      });
    }
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickGeoItem({
    required String title,
    required List<GeoLocationItem> options,
    required bool isLoading,
    required VoidCallback? onRetry,
    required ValueChanged<GeoLocationItem> onSelected,
  }) async {
    final searchCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final q = searchCtrl.text.trim().toLowerCase();
          final filtered = q.isEmpty
              ? options
              : options
                    .where(
                      (o) =>
                          o.displayLabel.toLowerCase().contains(q) ||
                          o.nameEn.toLowerCase().contains(q) ||
                          o.nameKm.toLowerCase().contains(q),
                    )
                    .toList();
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            builder: (_, scrollCtrl) => Column(
              children: [
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: (_) => setSheetState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ស្វែងរក (Search)...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      filled: true,
                      fillColor: _surfaceBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (isLoading)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (filtered.isEmpty)
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _geoError ?? 'មិនមានទិន្នន័យទេ',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            if (onRetry != null) ...[
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  onRetry();
                                },
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text('ព្យាយាមម្តងទៀត'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      controller: scrollCtrl,
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final item = filtered[i];
                        return ListTile(
                          title: Text(item.displayLabel),
                          onTap: () {
                            onSelected(item);
                            Navigator.of(ctx).pop();
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
    searchCtrl.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('សូមបំពេញ ឈ្មោះអ្នកទទួល')));
      return;
    }
    if (_phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('សូមបំពេញ លេខទូរស័ព្ទ')));
      return;
    }
    if (_streetCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមបំពេញ ផ្ទះលេខ ផ្លូវ ឬទីតាំងសម្គាល់')),
      );
      return;
    }
    final label = _labelCtrl.text.trim().isEmpty
        ? 'ផ្ទះ (Home)'
        : _labelCtrl.text.trim();

    final addr = StoredAddress(
      id:
          widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      label: label,
      recipientName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      province: _province,
      district: _district,
      commune: _commune,
      village: _village,
      streetAddress: _streetCtrl.text.trim(),
      carrier: _carrier,
      isDefault: _isDefault,
    );
    await ref.read(addressesProvider.notifier).saveAddress(addr);
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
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
          widget.existing == null
              ? (isKm ? 'បន្ថែមអាសយដ្ឋានថ្មី' : 'Add New Address')
              : (isKm ? 'កែប្រែអាសយដ្ឋាន' : 'Edit Address'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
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
                TextField(
                  controller: _labelCtrl,
                  decoration: InputDecoration(
                    labelText: isKm
                        ? 'ឈ្មោះទីតាំង / ស្លាកអាសយដ្ឋាន *'
                        : 'Address Label *',
                    hintText: isKm
                        ? 'ឧ. ផ្ទះ, ការិយាល័យ, ខុនដូ...'
                        : 'e.g. Home, Office, Condo...',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: isKm ? 'ឈ្មោះអ្នកទទួល *' : 'Recipient Name *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'លេខទូរស័ព្ទ *',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ទីតាំងដឹកជញ្ជូន (CAMBODIA ADDRESS)',
                      style: TextStyle(
                        color: _royalBlue,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'ជ្រើសតាមលំដាប់',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AddressPickerTile(
                  label: 'រាជធានី / ខេត្ត *',
                  value: _province,
                  onTap: () => _pickGeoItem(
                    title: 'រាជធានី / ខេត្ត',
                    options: _provinces,
                    isLoading: false,
                    onRetry: _initProvinces,
                    onSelected: (item) {
                      setState(() {
                        _selectedProvince = item;
                        _province = item.displayLabel;
                        _selectedDistrict = null;
                        _selectedCommune = null;
                        _district = '';
                        _commune = '';
                        _village = '';
                        _districts = const [];
                        _communes = const [];
                        _villages = const [];
                      });
                      _loadDistricts(item.code);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                AddressPickerTile(
                  label: 'ខណ្ឌ / ស្រុក *',
                  value: _loadingDistricts
                      ? 'កំពុងទាញទិន្នន័យ...'
                      : (_district.isEmpty
                            ? 'ជ្រើសរើស ខណ្ឌ / ស្រុក'
                            : _district),
                  onTap: () => _pickGeoItem(
                    title: 'ខណ្ឌ / ស្រុក',
                    options: _districts,
                    isLoading: _loadingDistricts,
                    onRetry: _selectedProvince != null
                        ? () => _loadDistricts(_selectedProvince!.code)
                        : null,
                    onSelected: (item) {
                      setState(() {
                        _selectedDistrict = item;
                        _district = item.displayLabel;
                        _selectedCommune = null;
                        _commune = '';
                        _village = '';
                        _communes = const [];
                        _villages = const [];
                      });
                      _loadCommunes(item.code);
                    },
                  ),
                ),
                const SizedBox(height: 10),
                AddressPickerTile(
                  label: 'ឃុំ / សង្កាត់ *',
                  value: _loadingCommunes
                      ? 'កំពុងទាញទិន្នន័យ...'
                      : (_commune.isEmpty
                            ? 'ជ្រើសរើស ឃុំ / សង្កាត់'
                            : _commune),
                  onTap: () {
                    if (_selectedDistrict == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('សូមជ្រើសរើស ខណ្ឌ / ស្រុក ជាមុន'),
                        ),
                      );
                      return;
                    }
                    _pickGeoItem(
                      title: 'ឃុំ / សង្កាត់',
                      options: _communes,
                      isLoading: _loadingCommunes,
                      onRetry: () => _loadCommunes(_selectedDistrict!.code),
                      onSelected: (item) {
                        setState(() {
                          _selectedCommune = item;
                          _commune = item.displayLabel;
                          _village = '';
                          _villages = const [];
                        });
                        _loadVillages(item.code);
                      },
                    );
                  },
                ),
                const SizedBox(height: 10),
                AddressPickerTile(
                  label: 'ភូមិ *',
                  value: _loadingVillages
                      ? 'កំពុងទាញទិន្នន័យ...'
                      : (_village.isEmpty ? 'ជ្រើសរើស ភូមិ' : _village),
                  onTap: () {
                    if (_selectedCommune == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('សូមជ្រើសរើស ឃុំ / សង្កាត់ ជាមុន'),
                        ),
                      );
                      return;
                    }
                    _pickGeoItem(
                      title: 'ភូមិ',
                      options: _villages,
                      isLoading: _loadingVillages,
                      onRetry: () => _loadVillages(_selectedCommune!.code),
                      onSelected: (item) => setState(() {
                        _village = item.displayLabel;
                      }),
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _streetCtrl,
                  decoration: InputDecoration(
                    labelText: 'ផ្ទះលេខ ផ្លូវ ឬទីតាំងសម្គាល់ *',
                    filled: true,
                    fillColor: _surfaceBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                ),
              ],
            ),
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
                const Text(
                  'ក្រុមហ៊ុនដឹកជញ្ជូន (Delivery Service)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.8,
                  children: kDeliveryCarriers
                      .map(
                        (option) => DeliveryCarrierTile(
                          option: option,
                          selected: _carrier == option.name,
                          onTap: () => setState(() => _carrier = option.name),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isDefault,
                    activeTrackColor: _royalBlue,
                    title: const Text(
                      'កំណត់ជាអាសយដ្ឋានលំនាំដើម',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: const Text(
                      'ប្រើដោយស្វ័យប្រវត្តិពេលបញ្ជាទិញ',
                      style: TextStyle(fontSize: 11),
                    ),
                    onChanged: (v) => setState(() => _isDefault = v),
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
              child: Text(
                isKm ? 'បោះបង់' : 'Cancel',
                style: const TextStyle(fontWeight: FontWeight.w700),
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
                  'រក្សាទុកអាសយដ្ឋាន',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddressPickerTile extends StatelessWidget {
  const AddressPickerTile({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF1D4ED8),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF0B1329)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
