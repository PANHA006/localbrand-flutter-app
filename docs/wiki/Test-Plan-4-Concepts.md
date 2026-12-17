# Test Plan — 4 Testing Concepts (`localbrand.` Flutter App)

ឯកសារនេះកំណត់ផែនការធ្វើតេស្តសម្រាប់កម្មវិធី Flutter **localbrand.** ដោយផ្អែកលើ **គោលការណ៍តេស្តទាំង ៤ (4 Testing Concepts)** ដើម្បីធានាបាននូវភាពត្រឹមត្រូវនៃ Logic, ភាពស្អាតនៃ UI, ភាពត្រូវគ្នាជាមួយ Backend API, និងភាពធន់ក្នុងស្ថានភាពជាក់ស្តែង។

---

## គោលការណ៍ទី ១៖ Unit Testing (ការតេស្ត Logic និង Data Models)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ Business Logic, State Management (Riverpod Notifiers), URL Configuration, Data Parsing, និង Storage Persistence ដោយឯករាជ្យពី UI និង Network។
- **វិធីសាស្ត្រ**៖ ប្រើ `flutter_test` (`test(...)`), `ProviderContainer`, និង `SharedPreferences.setMockInitialValues({})`។
- **ឯកសារតេស្តពាក់ព័ន្ធ**៖
  - `test/api_foundation_test.dart` — ពិនិត្យ `AppConfig` (HTTPS fallback, 60s Render timeouts, debug/release URL)
  - `test/auth_service_test.dart` — ពិនិត្យ `AuthService` token storage, login, និង session restore
  - `test/cambodia_data_test.dart` — ពិនិត្យខេត្ត/ក្រុង, ក្រុមហ៊ុនដឹកជញ្ជូន, និងការបម្លែងរូបិយប័ណ្ណ USD/KHR
  - `test/cart_test.dart` — ពិនិត្យការគណនា Subtotal, បរិមាណទំនិញ, និង Promo Discount
  - `test/orders_test.dart` — ពិនិត្យ Model និង State នៃការកុម្ម៉ង់
  - `test/profile_avatar_persistence_test.dart` — ពិនិត្យការ Sync `avatarUrl` ទៅ Backend និងការស្តារឡើងវិញក្រោយ Logout/Refresh

---

## គោលការណ៍ទី ២៖ Widget Testing (ការតេស្ត UI Components & User Interaction)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ថា UI Widget បង្ហាញអត្ថបទខ្មែរ/អង់គ្លេសត្រឹមត្រូវ, Form Validation ដំណើរការ, ការចុចប៊ូតុងបើក Bottom Sheet/Dialog បានត្រឹមត្រូវ និងគ្មាន Layout Overflow។
- **វិធីសាស្ត្រ**៖ ប្រើ `testWidgets(...)`, `WidgetTester.pumpWidget`, `tap`, `enterText`, `ensureVisible`, និង `expect(find..., ...)`។
- **ឯកសារតេស្តពាក់ព័ន្ធ**៖
  - `test/splash_screen_test.dart` — ពិនិត្យ Brand Hero, Pills, និង Progress Footer
  - `test/auth_screen_test.dart` — ពិនិត្យ Validation, Sign In Error SnackBar, និងប៊ូតុង `Continue with Google`
  - `test/home_redesign_test.dart` — ពិនិត្យ Carousel, Categories, Flash Deals, Mood Pills, និង Size Picker
  - `test/shop_redesign_test.dart` — ពិនិត្យ Search/Sort, Color Swatches, Red Heart, និង Grid/List Toggle
  - `test/cart_redesign_test.dart` — ពិនិត្យ Free-Shipping Card, Steppers, និង Cross-Sell
  - `test/khqr_payment_screen_test.dart` — ពិនិត្យ `KhqrTicketCard`, ធនាគារ និង `KhqrSuccessSheet`
  - `test/vouchers_screen_test.dart` — ពិនិត្យ Redeem, VIP Banner, និង Coupon Tickets
  - `test/security_screen_test.dart` — ពិនិត្យ 2FA, Password, Sessions, និង Delete Account Card
  - `test/notifications_screen_test.dart` — ពិនិត្យ 72px Header, Filters, Feed, និង Mark All Read
  - `test/edit_profile_avatar_test.dart` — ពិនិត្យការប្តូរ និងលុបរូបភាពប្រវត្តិរូប
  - `test/widget_test.dart` — ពិនិត្យ Bottom Nav ៥ Tab, Language/Theme Toggle, និង Desktop/Mobile Layout

---

## គោលការណ៍ទី ៣៖ Integration & API Contract Testing (ការតេស្តលំហូរ និងទម្រង់ទិន្នន័យ)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់លំហូរឆ្លងទំព័រ (End-to-End Navigation Flows) និងភាពត្រូវគ្នានៃ JSON Contract រវាង Flutter Models និង Express/MongoDB Backend។
- **វិធីសាស្ត្រ**៖ ប្រើ `GoRouter` ពិតក្នុង `ProviderContainer` + Fake/Mock Services ដើម្បីតេស្ត Redirects និង Contract Parsing។
- **ឯកសារតេស្តពាក់ព័ន្ធ**៖
  - `test/router_auth_guard_test.dart` — ពិនិត្យ `appRouterProvider` Redirects ពេល Login, Logout, និង `401 Unauthorized`
  - `test/mongodb_contract_test.dart` — ពិនិត្យ JSON Schema Contract នៃ Products/Orders ពី MongoDB
  - `test/catalog_test.dart` — ពិនិត្យការផ្ទុក Catalog និងបង្ហាញលើ `LocalbrandApp`
  - `test/checkout_test.dart` — ពិនិត្យលំហូរ Checkout ជាមួយ Address, Carrier, និង Payment
  - `test/orders_redesign_test.dart` — ពិនិត្យការចុច Track ពី `OrdersScreen` ទៅ `OrderDetailScreen`
  - `test/track_order_screen_test.dart` — ពិនិត្យការស្វែងរក និងបង្ហាញ Timeline តាមលេខកុម្ម៉ង់
  - `test/payment_methods_test.dart` — ពិនិត្យ `PaymentMethodsScreen` និង `CardFormScreen`
  - `test/address_form_test.dart` — ពិនិត្យ `AddressFormScreen` ជាមួយ Label និង Pickers

---

## គោលការណ៍ទី ៤៖ Resilience, Cold-Start & Performance Testing (ការតេស្តភាពធន់ និងល្បឿន)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ថាកម្មវិធីមិនគាំងឬបាត់បង់ទិន្នន័យពេល Server យឺត (Render Cold Start), ពេល Offline, ពេល Polling ត្រូវគោរព Quota, និងបង្ហាញស្អាតលើគ្រប់ទំហំអេក្រង់។
- **វិធីសាស្ត្រ**៖ ប្រើ `Completer` ពន្យារពេល Server Response, Unreachable Service Simulation, Offline Bundled JSON Verification, និង Multi-Viewport Tests។
- **ករណីតេស្តសំខាន់ៗ**៖
  - `test/splash_screen_test.dart` — ផ្ទៀងផ្ទាត់ការរង់ចាំ Render Cold Start (~5s delay) និងប៊ូតុង `ព្យាយាមម្តងទៀត` / `បន្តចូលកម្មវិធី →` ពេល Server មិនឆ្លើយតប
  - `test/api_foundation_test.dart` — ផ្ទៀងផ្ទាត់ Timeout ៦០ វិនាទី និងចន្លោះពេល KHQR Poll ៣ វិនាទី (Bakong Quota Protection)
  - `test/address_form_test.dart` — ផ្ទៀងផ្ទាត់ `CambodiaGeoRepository` ផ្ទុកខេត្ត ២៥ និងស្រុក/ឃុំ/ភូមិ Offline ១០០%
  - `test/header_and_persistence_test.dart` — ផ្ទៀងផ្ទាត់ Scoped Persistence តាមគណនី User ពេល Refresh/Relogin
  - `test/widget_test.dart` — ផ្ទៀងផ្ទាត់ Responsive Layout ទាំង Mobile និង Desktop WebApp (គ្មាន RenderFlex Overflow)

---

## លក្ខណៈវិនិច្ឆ័យជោគជ័យ (Pass Criteria)
- `dart format --output=none --set-exit-if-changed lib test` → **0 formatting issues**
- `flutter analyze --no-pub` → **No issues found!**
- `flutter test --no-pub` → **100% of test cases pass** (គ្មាន Failed ឬ Pending Timers)
