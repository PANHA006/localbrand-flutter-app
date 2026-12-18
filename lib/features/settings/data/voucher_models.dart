enum VoucherStatus { active, expiringSoon, used, expired }

enum VoucherType { percent, freeShipping, fixedAmount, cashback }

class VoucherModel {
  final String id;
  final String code;
  final String titleKm;
  final String titleEn;
  final String descKm;
  final String descEn;
  final String discountBadge;
  final String subBadge;
  final double minSpendUsd;
  final String expiryLabel;
  final VoucherStatus status;
  final VoucherType type;
  final int colorHex;
  final String termsKm;

  const VoucherModel({
    required this.id,
    required this.code,
    required this.titleKm,
    required this.titleEn,
    required this.descKm,
    required this.descEn,
    required this.discountBadge,
    required this.subBadge,
    required this.minSpendUsd,
    required this.expiryLabel,
    required this.status,
    required this.type,
    required this.colorHex,
    required this.termsKm,
  });

  bool get isUsable =>
      status == VoucherStatus.active || status == VoucherStatus.expiringSoon;

  bool get isFreeShipping => type == VoucherType.freeShipping;

  /// គណនាចំនួនបញ្ចុះតម្លៃ (USD) ផ្អែកលើប្រភេទគូប៉ុង និង `subtotal`។
  double calculateDiscount(double subtotal) {
    if (subtotal <= 0 || subtotal < minSpendUsd) return 0.0;
    if (code.trim().toUpperCase() == 'TEST010') {
      if (subtotal <= 0.10) return 0.0;
      return double.parse((subtotal - 0.10).toStringAsFixed(2));
    }
    switch (type) {
      case VoucherType.percent:
        final pct =
            double.tryParse(discountBadge.replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0.0;
        return double.parse((subtotal * (pct / 100.0)).toStringAsFixed(2));
      case VoucherType.fixedAmount:
      case VoucherType.cashback:
        final amt =
            double.tryParse(discountBadge.replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0.0;
        return amt.clamp(0.0, subtotal).toDouble();
      case VoucherType.freeShipping:
        return 0.0;
    }
  }

  VoucherModel copyWith({VoucherStatus? status}) => VoucherModel(
    id: id,
    code: code,
    titleKm: titleKm,
    titleEn: titleEn,
    descKm: descKm,
    descEn: descEn,
    discountBadge: discountBadge,
    subBadge: subBadge,
    minSpendUsd: minSpendUsd,
    expiryLabel: expiryLabel,
    status: status ?? this.status,
    type: type,
    colorHex: colorHex,
    termsKm: termsKm,
  );

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    final statusName = (json['status'] ?? 'active').toString();
    final typeName = (json['type'] ?? 'percent').toString();
    return VoucherModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      titleKm: (json['titleKm'] ?? '').toString(),
      titleEn: (json['titleEn'] ?? '').toString(),
      descKm: (json['descKm'] ?? '').toString(),
      descEn: (json['descEn'] ?? '').toString(),
      discountBadge: (json['discountBadge'] ?? '').toString(),
      subBadge: (json['subBadge'] ?? '').toString(),
      minSpendUsd: (json['minSpendUsd'] as num?)?.toDouble() ?? 0,
      expiryLabel: (json['expiryLabel'] ?? '').toString(),
      status: VoucherStatus.values.firstWhere(
        (e) => e.name == statusName,
        orElse: () => VoucherStatus.active,
      ),
      type: VoucherType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => VoucherType.percent,
      ),
      colorHex: (json['colorHex'] as num?)?.toInt() ?? 0xFF2563EB,
      termsKm: (json['termsKm'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'titleKm': titleKm,
    'titleEn': titleEn,
    'descKm': descKm,
    'descEn': descEn,
    'discountBadge': discountBadge,
    'subBadge': subBadge,
    'minSpendUsd': minSpendUsd,
    'expiryLabel': expiryLabel,
    'status': status.name,
    'type': type.name,
    'colorHex': colorHex,
    'termsKm': termsKm,
  };

  static const VoucherModel test010Voucher = VoucherModel(
    id: 'v-test010',
    code: 'TEST010',
    titleKm: 'គូប៉ុងតេស្តបង់ប្រាក់ត្រឹម \$0.10',
    titleEn: 'Test Payment Voucher (\$0.10 Total)',
    descKm:
        'បញ្ចុះតម្លៃសរុបមកត្រឹម \$0.10 (រួមទាំងដឹកជញ្ជូន) សម្រាប់សាកល្បង KHQR',
    descEn: 'Discounts order total to \$0.10 (free delivery) for KHQR testing',
    discountBadge: '\$0.10',
    subBadge: 'TEST',
    minSpendUsd: 0.0,
    expiryLabel: 'សុពលភាព៖ សម្រាប់សាកល្បង',
    status: VoucherStatus.active,
    type: VoucherType.fixedAmount,
    colorHex: 0xFF0EA5E9,
    termsKm: '• បញ្ចុះតម្លៃសរុបមកត្រឹម \$0.10 ដោយស្វ័យប្រវត្តិ\n• ដឹកជញ្ជូនឥតគិតថ្លៃគ្រប់ខេត្ត/ក្រុង\n• ប្រើសម្រាប់សាកល្បងការបង់ប្រាក់ KHQR',
  );

  static const List<VoucherModel> defaultVouchers = [
    test010Voucher,
    VoucherModel(
      id: 'v-welcome10',
      code: 'WELCOME10',
      titleKm: 'បញ្ចុះតម្លៃ 10% សម្រាប់ការកុម្ម៉ង់',
      titleEn: '10% Off Your Order',
      descKm: 'ប្រើបានលើសម្លៀកបំពាក់ និង ស្បែកជើងទាំងអស់',
      descEn: 'Valid on all apparel and footwear',
      discountBadge: '10%',
      subBadge: 'OFF',
      minSpendUsd: 10.0,
      expiryLabel: 'ផុតកំណត់៖ 31 ធ្នូ 2026',
      status: VoucherStatus.active,
      type: VoucherType.percent,
      colorHex: 0xFF2563EB,
      termsKm: '• បញ្ចុះតម្លៃ 10% លើទំនិញគ្រប់ប្រភេទ\n• ការទិញអប្បបរមា \$10.00\n• ប្រើបានម្ដងក្នុងមួយការកុម្ម៉ង់',
    ),
    VoucherModel(
      id: 'v-freeship',
      code: 'FREESHIPPP',
      titleKm: 'ដឹកជញ្ជូនឥតគិតថ្លៃទូទាំងប្រទេស',
      titleEn: 'Free Nationwide Delivery',
      descKm: 'VET Express & J&T Express ដោយឥតគិតថ្លៃ',
      descEn: 'Free shipping via VET Express & J&T Express',
      discountBadge: 'FREE',
      subBadge: 'SHIPPING',
      minSpendUsd: 15.0,
      expiryLabel: 'ផុតកំណត់៖ 28 ធ្នូ 2026',
      status: VoucherStatus.active,
      type: VoucherType.freeShipping,
      colorHex: 0xFF10B981,
      termsKm: '• ដឹកជញ្ជូនឥតគិតថ្លៃទូទាំង ២៥ រាជធានី-ខេត្ត\n• ការទិញអប្បបរមា \$15.00',
    ),
    VoucherModel(
      id: 'v-street5',
      code: 'STREET5',
      titleKm: 'បញ្ចុះតម្លៃ \$5.00 ឈុត Streetwear',
      titleEn: '\$5.00 Off Streetwear',
      descKm: 'ពិសេសសម្រាប់អាវយឺត និង ខោជើងធំ localbrand.',
      descEn: 'Special for localbrand. tees & wide-leg pants',
      discountBadge: '\$5.00',
      subBadge: 'OFF',
      minSpendUsd: 25.0,
      expiryLabel: 'ផុតកំណត់៖ 25 ធ្នូ 2026',
      status: VoucherStatus.expiringSoon,
      type: VoucherType.fixedAmount,
      colorHex: 0xFF7C3AED,
      termsKm: '• បញ្ចុះតម្លៃ \$5.00 ពេលទិញចាប់ពី \$25.00\n• សុពលភាពដល់ 25 ធ្នូ 2026',
    ),
    VoucherModel(
      id: 'v-abapay3',
      code: 'ABAPAY3',
      titleKm: 'ទូទាត់តាម ABA PAY / KHQR បញ្ចុះ \$3',
      titleEn: '\$3.00 Cashback with ABA / KHQR',
      descKm: 'សម្រាប់ការទូទាត់តាម KHQR ឬ កាត Visa',
      descEn: 'Valid for KHQR or Visa checkout',
      discountBadge: '\$3.00',
      subBadge: 'CASHBACK',
      minSpendUsd: 20.0,
      expiryLabel: 'ផុតកំណត់៖ 15 មករា 2027',
      status: VoucherStatus.active,
      type: VoucherType.cashback,
      colorHex: 0xFFD97706,
      termsKm: '• ទទួលបានការបញ្ចុះ/Cashback \$3.00\n• ការទិញអប្បបរមា \$20.00 តាម KHQR / ABA',
    ),
    VoucherModel(
      id: 'v-newuser5',
      code: 'NEWUSER5',
      titleKm: 'គូប៉ុងស្វាគមន៍សមាជិកថ្មី',
      titleEn: 'New Member Welcome \$5 Off',
      descKm: 'ផ្ដល់ជូនពិសេសសម្រាប់សមាជិកថ្មីទាំងអស់',
      descEn: 'Welcome gift for all new members',
      discountBadge: '\$5.00',
      subBadge: 'OFF',
      minSpendUsd: 15.0,
      expiryLabel: 'ផុតកំណត់៖ 31 មករា 2027',
      status: VoucherStatus.active,
      type: VoucherType.fixedAmount,
      colorHex: 0xFF0EA5E9,
      termsKm: '• ផ្ដល់ជូនដោយស្វ័យប្រវត្តិសម្រាប់សមាជិកថ្មី\n• ការទិញអប្បបរមា \$15.00',
    ),
    VoucherModel(
      id: 'v-flash12',
      code: 'FLASH12',
      titleKm: 'ប្រូម៉ូសិនចុងសប្តាហ៍ 12%',
      titleEn: '12% Weekend Flash Promo',
      descKm: 'បានផុតកំណត់កាលពីថ្ងៃទី 01 ធ្នូ 2026',
      descEn: 'Expired on Dec 01, 2026',
      discountBadge: '12%',
      subBadge: 'OFF',
      minSpendUsd: 30.0,
      expiryLabel: 'ផុតកំណត់៖ 01 ធ្នូ 2026',
      status: VoucherStatus.expired,
      type: VoucherType.percent,
      colorHex: 0xFF94A3B8,
      termsKm: '• គូប៉ុងនេះបានផុតកំណត់ហើយ',
    ),
  ];
}
