class DeliveryAddressOption {
  final String id;
  final String label;
  final String labelKm;
  final String detail;

  const DeliveryAddressOption({
    required this.id,
    required this.label,
    required this.labelKm,
    required this.detail,
  });
}

class VoucherOption {
  final String code;
  final String title;
  final String titleKm;
  final String desc;
  final String descKm;

  const VoucherOption({
    required this.code,
    required this.title,
    required this.titleKm,
    required this.desc,
    required this.descKm,
  });
}

const kCartDeliveryAddresses = [
  DeliveryAddressOption(
    id: 'home',
    label: 'Home',
    labelKm: 'ផ្ទះ',
    detail: 'Street 271, Toul Tom Poung, Phnom Penh',
  ),
  DeliveryAddressOption(
    id: 'office',
    label: 'Office',
    labelKm: 'ការិយាល័យ',
    detail: 'Preah Norodom Blvd, Floor 8, Phnom Penh',
  ),
];

const kCartVoucherOptions = [
  VoucherOption(
    code: 'WELCOME10',
    title: '10% Welcome Discount',
    titleKm: 'បញ្ចុះតម្លៃស្វាគមន៍ 10%',
    desc: '10% off your order for new shoppers',
    descKm: 'បញ្ចុះតម្លៃ 10% សម្រាប់ការបញ្ជាទិញ',
  ),
];
