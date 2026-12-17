import 'cambodia_data.dart';

/// ការកំណត់ promo banner នៅលើទំព័រ Home។
///
/// **ហេតុអ្វី hardcoded?** ពីមុន banner នេះអានពី Firebase Remote Config
/// ប៉ុន្តែគ្មានតម្លៃណាមួយត្រូវបានកំណត់នៅ Firebase ទេ ដូច្នេះវាតែងតែធ្លាក់មក
/// លើតម្លៃ default នេះដូចគ្នា។ Backend ក៏គ្មាន endpoint សម្រាប់ banner ដែរ។
///
/// ⚠️ [promoCode] ត្រូវតែត្រូវគ្នានឹងកូដដែល cart ទទួលយក។ ដូច្នេះវាភ្ជាប់ទៅ
/// [kSupportedCouponCode] ដោយផ្ទាល់ — បើកូដបញ្ចុះតម្លៃផ្លាស់ប្តូរ ត្រូវផ្លាស់
/// តែនៅ `cambodia_data.dart` (និង backend) ហើយ banner នឹងតាមដោយស្វ័យប្រវត្តិ។
class PromoBannerConfig {
  final bool enabled;
  final String title;
  final String subtitle;
  final String promoCode;

  const PromoBannerConfig({
    required this.enabled,
    required this.title,
    required this.subtitle,
    required this.promoCode,
  });
}

const PromoBannerConfig kPromoBanner = PromoBannerConfig(
  enabled: true,
  title: 'Special 10% Off First Order',
  subtitle: 'Use code WELCOME10 at checkout · Free delivery \$50+',
  promoCode: kSupportedCouponCode,
);
