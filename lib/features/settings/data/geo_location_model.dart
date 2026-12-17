class GeoLocationItem {
  final String code;
  final String nameEn;
  final String nameKm;
  final String typeEn;
  final String typeKm;

  const GeoLocationItem({
    required this.code,
    required this.nameEn,
    required this.nameKm,
    this.typeEn = '',
    this.typeKm = '',
  });

  String get displayLabel {
    if (nameEn.isNotEmpty && nameKm.isNotEmpty) {
      return '$nameEn ($nameKm)';
    }
    return nameEn.isNotEmpty ? nameEn : nameKm;
  }

  factory GeoLocationItem.fromGazetteerMap(Map<String, dynamic> map) {
    return GeoLocationItem(
      code: (map['code'] ?? map['province_code'] ?? '').toString().trim(),
      nameEn: (map['nameEn'] ?? map['name_en'] ?? map['province_en'] ?? '')
          .toString()
          .trim(),
      nameKm: (map['nameKm'] ?? map['name_km'] ?? map['province_kh'] ?? '')
          .toString()
          .trim(),
      typeEn: (map['type_en'] ?? '').toString().trim(),
      typeKm: (map['type_km'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toMap() => {
    'code': code,
    'name_en': nameEn,
    'name_km': nameKm,
    'type_en': typeEn,
    'type_km': typeKm,
  };
}
