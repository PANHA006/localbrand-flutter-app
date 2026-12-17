class StoredAddress {
  final String id;
  final String label;
  final String recipientName;
  final String phone;
  final String province;
  final String district;
  final String commune;
  final String village;
  final String streetAddress;
  final String carrier;
  final bool isDefault;

  const StoredAddress({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.province,
    required this.district,
    required this.commune,
    required this.village,
    required this.streetAddress,
    required this.carrier,
    this.isDefault = false,
  });

  StoredAddress copyWith({bool? isDefault}) => StoredAddress(
    id: id,
    label: label,
    recipientName: recipientName,
    phone: phone,
    province: province,
    district: district,
    commune: commune,
    village: village,
    streetAddress: streetAddress,
    carrier: carrier,
    isDefault: isDefault ?? this.isDefault,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'recipientName': recipientName,
    'phone': phone,
    'province': province,
    'district': district,
    'commune': commune,
    'village': village,
    'streetAddress': streetAddress,
    'carrier': carrier,
    'isDefault': isDefault,
  };

  factory StoredAddress.fromJson(Map<String, dynamic> json) => StoredAddress(
    id: (json['id'] ?? '').toString(),
    label: (json['label'] ?? 'ផ្ទះ (Home)').toString(),
    recipientName: (json['recipientName'] ?? '').toString(),
    phone: (json['phone'] ?? '').toString(),
    province: (json['province'] ?? 'Phnom Penh (រាជធានីភ្នំពេញ)').toString(),
    district: (json['district'] ?? '').toString(),
    commune: (json['commune'] ?? '').toString(),
    village: (json['village'] ?? '').toString(),
    streetAddress: (json['streetAddress'] ?? '').toString(),
    carrier: (json['carrier'] ?? 'VET Express').toString(),
    isDefault: json['isDefault'] == true,
  );
}
