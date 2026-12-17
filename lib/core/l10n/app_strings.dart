class AppStrings {
  final String lang;
  const AppStrings(this.lang);

  bool get isKm => lang == 'km';

  String get announcement => isKm
      ? 'ដឹកជញ្ជូនទូទាំង 25 ខេត្ត/ក្រុង តាម VET & J&T Express · ទូទាត់តាម KHQR, ABA & ACLEDA (Free \$50+)'
      : '25-Province delivery via VET & J&T Express · Pay via KHQR, ABA & ACLEDA (Free \$50+)';

  String get home => isKm ? 'ទំព័រដើម' : 'Home';
  String get shop => isKm ? 'ទំនិញ' : 'Shop';
  String get cart => isKm ? 'កន្ត្រកទំនិញ' : 'Bag';
  String get wishlist => isKm ? 'បញ្ជីចង់បាន' : 'Wishlist';
  String get account => isKm ? 'គណនី' : 'Account';
  String get settings => isKm ? 'ការកំណត់' : 'Settings';
  String get language => isKm ? 'ភាសា (Language)' : 'Language';
  String get appearance => isKm ? 'រូបរាង (Theme)' : 'Appearance';
  String get darkMode => isKm ? 'ផ្ទាំងងងឹត (Dark Mode)' : 'Dark Mode';
  String get defaultDelivery =>
      isKm ? 'ការដឹកជញ្ជូនលំនាំដើម' : 'Default Delivery';
  String get storeInfo => isKm ? 'ព័ត៌មានហាង' : 'Store Information';
  String get freeShippingNote => isKm
      ? 'ដឹកជញ្ជូនឥតគិតថ្លៃសម្រាប់ការទិញចាប់ពី \$50+'
      : 'Free shipping on orders \$50+';
  String get customerProfile =>
      isKm ? 'ព័ត៌មានអតិថិជនលំនាំដើម' : 'Customer Profile';
  String get saveProfile => isKm ? 'រក្សាទុកព័ត៌មាន' : 'Save Profile';
  String get profileSaved =>
      isKm ? 'បានរក្សាទុកព័ត៌មានរួចរាល់' : 'Profile saved';
  String get showKhr =>
      isKm ? 'បង្ហាញតម្លៃជាប្រាក់រៀល (KHR)' : 'Show KHR Riel Currency';
  String get notifications =>
      isKm ? 'ការជូនដំណឹង & ទិន្នន័យ' : 'Notifications & Storage';
  String get promoAlerts =>
      isKm ? 'ទទួលដំណឹងប្រូម៉ូសិនថ្មីៗ' : 'Promotion Alerts';
  String get clearData =>
      isKm ? 'សម្អាតទិន្នន័យកន្ត្រក & បញ្ជីចង់បាន' : 'Clear Bag & Wishlist';
  String get clearDataSuccess =>
      isKm ? 'បានសម្អាតទិន្នន័យរួចរាល់' : 'Cleared saved bag and wishlist';
  String get supportAbout => isKm ? 'ជំនួយ & អំពីហាង' : 'Support & About';
  String get telegramSupport => isKm
      ? 'ទំនាក់ទំនងតាម Telegram (@localbrand_kh)'
      : 'Telegram Support (@localbrand_kh)';

  String get heroEyebrow => isKm
      ? 'The good things, made to last · ប្រណីតភាពប្រចាំថ្ងៃ'
      : 'The good things, made to last';
  String get heroTitle =>
      isKm ? 'Less, but so much better.' : 'Less, but so much better.';
  String get heroCopy => isKm
      ? 'ផលិតផលដែលរចនាឡើងយ៉ាងយកចិត្តទុកដាក់សម្រាប់ជីវិតរស់នៅប្រចាំថ្ងៃ។ គុណភាពខ្ពស់ ស្រស់ស្អាត និងធន់យូរអង្វែង។'
      : 'Considered essentials for the everyday. Thoughtfully made with lasting materials and quiet detail.';
  String get heroCta => isKm ? 'ស្វែងរកទំនិញពេញនិយម' : 'Explore Bestsellers';

  String get bestsellers => isKm ? 'ទំនិញលក់ដាច់បំផុត' : 'Bestsellers';
  String get newArrivals => isKm ? 'ទំនិញមកដល់ថ្មី' : 'New Arrivals';
  String get searchHint => isKm ? 'ស្វែងរកទំនិញ...' : 'Search products...';
  String get addToBag => isKm ? 'ដាក់ក្នុងកន្ត្រក' : 'Add to Bag';
  String get all => isKm ? 'ទាំងអស់' : 'All';

  String get cartEmpty =>
      isKm ? 'កន្ត្រកទំនិញរបស់អ្នកនៅទទេ' : 'Your bag is empty';
  String get cartEmptyDesc => isKm
      ? 'មិនទាន់មានទំនិញក្នុងកន្ត្រកនៅឡើយទេ។ ជ្រើសរើសទំនិញដែលអ្នកពេញចិត្តឥឡូវនេះ។'
      : 'Looks like you have not added anything yet. Explore our essentials to get started.';
  String get browseShop => isKm ? 'ទៅមើលទំនិញ' : 'Browse Shop';

  String get orderSummary => isKm ? 'សង្ខេបការកុម្ម៉ង់' : 'Order Summary';
  String get couponHint =>
      isKm ? 'ប្រើកូដ WELCOME10 (បញ្ចុះ 10%)' : 'Use WELCOME10 for 10% off';
  String get apply => isKm ? 'យល់ព្រម' : 'Apply';
  String get subtotal => isKm ? 'តម្លៃទំនិញសរុប' : 'Subtotal';
  String get discount => isKm ? 'បញ្ចុះតម្លៃ (10%)' : 'Discount (10%)';
  String get shipping => isKm ? 'សេវាដឹកជញ្ជូន' : 'Shipping';
  String get free => isKm ? 'ឥតគិតថ្លៃ' : 'Free';
  String get total => isKm ? 'ទឹកប្រាក់សរុប' : 'Total';
  String get checkout => isKm ? 'បន្តទៅទូទាត់ប្រាក់' : 'Proceed to Checkout';

  String get checkoutTitle => isKm ? 'ការទូទាត់ប្រាក់' : 'Checkout';
  String get recipientName => isKm ? 'ឈ្មោះអ្នកទទួល *' : 'Recipient Name *';
  String get phoneTelegram =>
      isKm ? 'លេខទូរស័ព្ទ / Telegram *' : 'Phone / Telegram *';
  String get province => isKm ? 'រាជធានី / ខេត្ត *' : 'Province / City *';
  String get district =>
      isKm ? 'ខណ្ឌ / ស្រុក / សង្កាត់ *' : 'District / Khan *';
  String get address =>
      isKm ? 'ផ្ទះលេខ ផ្លូវ ឬទីតាំងសម្គាល់ *' : 'House No., Street, Landmark *';
  String get carrierTitle =>
      isKm ? 'ជ្រើសរើសក្រុមហ៊ុនដឹកជញ្ជូន' : 'Delivery Partner';
  String get paymentTitle => isKm ? 'ជ្រើសរើសវិធីទូទាត់' : 'Payment Method';
  String get placeOrder => isKm ? 'បញ្ជាក់ការកុម្ម៉ង់' : 'Confirm Order';

  String get wishlistEmpty =>
      isKm ? 'បញ្ជីចង់បាននៅទទេ' : 'Your wishlist is empty';

  String get sortFeatured => isKm ? 'ពេញនិយម' : 'Featured';
  String get sortLowHigh => isKm ? 'តម្លៃ៖ ទាប-ខ្ពស់' : 'Price: Low-High';
  String get sortHighLow => isKm ? 'តម្លៃ៖ ខ្ពស់-ទាប' : 'Price: High-Low';
  String get noProductsFound => isKm ? 'រកមិនឃើញទំនិញទេ' : 'No products found';
  String get resetFilter => isKm ? 'បង្ហាញទាំងអស់វិញ' : 'Reset Filters';
  String get colorLabel => isKm ? 'ពណ៌' : 'Color';
  String get stockLabel => isKm ? 'ស្តុក' : 'Stock';
  String get quantityLabel => isKm ? 'ចំនួន' : 'Qty';
  String get sectionShipping =>
      isKm ? '01 — ព័ត៌មានដឹកជញ្ជូន' : '01 — Shipping Details';
  String get sectionCarrier =>
      isKm ? '02 — ក្រុមហ៊ុនដឹកជញ្ជូន' : '02 — Delivery Partner';
  String get sectionPayment =>
      isKm ? '03 — វិធីទូទាត់ប្រាក់' : '03 — Payment Method';

  String categoryLabel(String category) {
    if (!isKm) return category == 'All' ? all : category;
    switch (category) {
      case 'All':
        return all;
      case 'Bags':
        return 'កាតាប & កាបូប';
      case 'Shoes':
        return 'ស្បែកជើង';
      case 'Travel':
        return 'ធ្វើដំណើរ';
      case 'Clothing':
        return 'សម្លៀកបំពាក់';
      case 'Accessories':
        return 'គ្រឿងតុបតែង';
      default:
        return category;
    }
  }
}
