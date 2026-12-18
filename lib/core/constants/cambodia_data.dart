import 'package:intl/intl.dart';

const List<String> cambodiaProvinces = [
  'Phnom Penh (រាជធានីភ្នំពេញ)',
  'Siem Reap (ខេត្តសៀមរាប)',
  'Battambang (ខេត្តបាត់ដំបង)',
  'Preah Sihanouk (ខេត្តព្រះសីហនុ)',
  'Kampot (ខេត្តកំពត)',
  'Kandal (ខេត្តកណ្តាល)',
  'Kampong Cham (ខេត្តកំពង់ចាម)',
  'Kampong Speu (ខេត្តកំពង់ស្ពឺ)',
  'Kampong Chhnang (ខេត្តកំពង់ឆ្នាំង)',
  'Kampong Thom (ខេត្តកំពង់ធំ)',
  'Takeo (ខេត្តតាកែវ)',
  'Prey Veng (ខេត្តព្រៃវែង)',
  'Svay Rieng (ខេត្តស្វាយរៀង)',
  'Pursat (ខេត្តពោធិ៍សាត់)',
  'Koh Kong (ខេត្តកោះកុង)',
  'Kratie (ខេត្តក្រចេះ)',
  'Stung Treng (ខេត្តស្ទឹងត្រែង)',
  'Mondulkiri (ខេត្តមណ្ឌលគិរី)',
  'Ratanakiri (ខេត្តរតនគិរី)',
  'Preah Vihear (ខេត្តព្រះវិហារ)',
  'Oddar Meanchey (ខេត្តឧត្តរមានជ័យ)',
  'Banteay Meanchey (ខេត្តបន្ទាយមានជ័យ)',
  'Pailin (ខេត្តប៉ៃលិន)',
  'Tboung Khmum (ខេត្តត្បូងឃ្មុំ)',
  'Kep (ខេត្តកែប)',
];

enum ShippingCarrier { vet, jnt }

enum PaymentMethod { khqr, aba, acleda, cod }

enum CurrencyDisplayMode { usd, khr }

// ---------------------------------------------------------------------------
// តម្លៃ និងការដឹកជញ្ជូន — ត្រូវដូច backend `routes/orders.js` ១០០%
// ---------------------------------------------------------------------------

/// អត្រាប្តូរប្រាក់ដែល backend ប្រើ (`KHR_RATE` ក្នុង `routes/orders.js`)។
const double kKhrRate = 4100;

/// ដឹកជញ្ជូនឥតគិតថ្លៃពេល `afterDiscount >= 50` (ឬខេត្តភ្នំពេញ)។
const double kFreeShippingThreshold = 50.0;

/// ថ្លៃដឹកជញ្ជូនតាមក្រុមហ៊ុន (backend: VET 2.00, JND 2.50)។
const double kVetShippingFee = 2.00;
const double kJndShippingFee = 2.50;

/// Backend គាំទ្រតែកូដនេះ (បញ្ចុះ 10%) និង `TEST010` (បញ្ចុះសល់ $0.10 សម្រាប់តេស្ត)។
const String kSupportedCouponCode = 'WELCOME10';
const String kTestTenCentsCouponCode = 'TEST010';
const double kTestTenCentsTargetTotal = 0.10;
const double kCouponDiscountRate = 0.10;

/// តម្លៃដែល backend នឹងគណនាសម្រាប់ coupon។
/// Client ប្រើសម្រាប់បង្ហាញប៉ុណ្ណោះ — server នៅតែគណនាឡើងវិញ។
double calculateCouponDiscount(String? code, double subtotal) {
  if (code == null || subtotal <= 0) return 0;
  final normalized = code.trim().toUpperCase();
  if (normalized == kTestTenCentsCouponCode) {
    if (subtotal <= kTestTenCentsTargetTotal) return 0;
    return double.parse(
      (subtotal - kTestTenCentsTargetTotal).toStringAsFixed(2),
    );
  }
  if (normalized != kSupportedCouponCode) return 0;
  return double.parse((subtotal * kCouponDiscountRate).toStringAsFixed(2));
}

/// Backend ពិនិត្យ `selectedProvince.includes('Phnom Penh')`។
bool isPhnomPenhProvince(String province) => province.contains('Phnom Penh');

/// ត្រូវដូច backend៖
/// - Phnom Penh → ឥតគិតថ្លៃ
/// - afterDiscount ≥ 50 → ឥតគិតថ្លៃ
/// - ផ្សេងទៀត VET 2.00 / JND 2.50
double calculateShippingFee({
  required double subtotalAfterDiscount,
  required String province,
  required ShippingCarrier carrier,
  String? couponCode,
}) {
  if (couponCode?.trim().toUpperCase() == kTestTenCentsCouponCode) return 0.0;
  if (subtotalAfterDiscount <= 0) return 0.0;
  if (isPhnomPenhProvince(province)) return 0.0;
  if (subtotalAfterDiscount >= kFreeShippingThreshold) return 0.0;
  return carrier == ShippingCarrier.vet ? kVetShippingFee : kJndShippingFee;
}

double calculateTotalKhr(double totalUsd) =>
    (totalUsd * kKhrRate).roundToDouble();

// ---------------------------------------------------------------------------
// ការបង្ហាញតម្លៃ
// ---------------------------------------------------------------------------

String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatRiel(double usdAmount) {
  final riel = (usdAmount * kKhrRate).round();
  final formatted = NumberFormat('#,###').format(riel);
  return '៛$formatted';
}

String formatPrice(double usdAmount, CurrencyDisplayMode mode) {
  switch (mode) {
    case CurrencyDisplayMode.usd:
      return formatMoney(usdAmount);
    case CurrencyDisplayMode.khr:
      return formatRiel(usdAmount);
  }
}
