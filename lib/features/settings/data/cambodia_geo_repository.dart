import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'geo_location_model.dart';

typedef AssetStringLoader = Future<String> Function(String key);

class CambodiaGeoRepository {
  static const _assetPath = 'assets/data/cambodia_gazetteer.json';

  final AssetStringLoader _loadAsset;

  List<GeoLocationItem>? _provinces;
  Map<String, List<GeoLocationItem>>? _districtsByProvince;
  Map<String, List<GeoLocationItem>>? _communesByDistrict;
  Map<String, List<GeoLocationItem>>? _villagesByCommune;

  CambodiaGeoRepository({AssetStringLoader? loadAsset})
    : _loadAsset = loadAsset ?? rootBundle.loadString;

  Future<void> _ensureLoaded() async {
    if (_provinces != null) return;

    final raw = await _loadAsset(_assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    _provinces = _parseItems(decoded['provinces']);
    _districtsByProvince = _groupByParent(decoded['districts'], 'provinceCode');
    _communesByDistrict = _groupByParent(decoded['communes'], 'districtCode');
    _villagesByCommune = _groupByParent(decoded['villages'], 'communeCode');
  }

  List<GeoLocationItem> _parseItems(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (e) => GeoLocationItem.fromGazetteerMap(Map<String, dynamic>.from(e)),
        )
        .where((e) => e.displayLabel.isNotEmpty)
        .toList();
  }

  Map<String, List<GeoLocationItem>> _groupByParent(
    dynamic raw,
    String parentKey,
  ) {
    final grouped = <String, List<GeoLocationItem>>{};
    if (raw is! List) return grouped;

    for (final entry in raw) {
      if (entry is! Map) continue;
      final map = Map<String, dynamic>.from(entry);
      final parentCode = (map[parentKey] ?? map['parentCode'] ?? '')
          .toString()
          .trim();
      if (parentCode.isEmpty) continue;
      final item = GeoLocationItem.fromGazetteerMap(map);
      if (item.displayLabel.isEmpty) continue;
      grouped.putIfAbsent(parentCode, () => []).add(item);
    }
    return grouped;
  }

  /// ទាញយករាជធានី/ខេត្តទាំង ២៥ ពី Local Asset (ល្បឿន < 50ms, មិនត្រូវការអ៊ីនធឺណិត)។
  Future<List<GeoLocationItem>> fetchProvinces() async {
    await _ensureLoaded();
    return _provinces ?? const [];
  }

  /// ទាញយក ខណ្ឌ / ស្រុក / ក្រុង តាម `provinceCode` (ឧ. '06')។
  Future<List<GeoLocationItem>> fetchDistricts(String provinceCode) async {
    final code = provinceCode.trim();
    if (code.isEmpty) return const [];
    await _ensureLoaded();
    return _districtsByProvince?[code] ?? const [];
  }

  /// ទាញយក ឃុំ / សង្កាត់ តាម `districtCode` (ឧ. '0601')។
  Future<List<GeoLocationItem>> fetchCommunes(String districtCode) async {
    final code = districtCode.trim();
    if (code.isEmpty) return const [];
    await _ensureLoaded();
    return _communesByDistrict?[code] ?? const [];
  }

  /// ទាញយក ភូមិ តាម `communeCode` (ឧ. '060101')។
  Future<List<GeoLocationItem>> fetchVillages(String communeCode) async {
    final code = communeCode.trim();
    if (code.isEmpty) return const [];
    await _ensureLoaded();
    return _villagesByCommune?[code] ?? const [];
  }
}

final cambodiaGeoRepositoryProvider = Provider<CambodiaGeoRepository>(
  (ref) => CambodiaGeoRepository(),
);
