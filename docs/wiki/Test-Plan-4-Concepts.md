# Test Plan — 4 Testing Concepts (`localbrand.` Flutter App)

ឯកសារនេះកំណត់ផែនការធ្វើតេស្តសម្រាប់កម្មវិធី **`localbrand.`** ដោយផ្អែកលើ **គោលការណ៍តេស្តទាំង ៤ កម្រិត (4 Testing Concepts)** ពីកម្រិតកូដតូចបំផុត រហូតដល់ការវាយតម្លៃដោយអ្នកប្រើប្រាស់ពិតមុនពេលដាក់ឱ្យប្រើប្រាស់។

---

## 1. តារាងប្រៀបធៀបកម្រិតតេស្តទាំង ៤ (Overview Comparison)

| Level | Scope (វិសាលភាព) | Who Does It | Main Question Answered |
| :--- | :--- | :--- | :--- |
| **1. Unit Testing** | Single function / method / class | Developers | Does this small piece of logic work? |
| **2. Integration Testing** | Connected modules / services / APIs | Developers or QA engineers | Do these parts talk to each other properly? |
| **3. System Testing** | Entire integrated application | QA / Test engineers | Does the whole system meet requirements end-to-end? |
| **4. User Acceptance Testing (UAT)** | Real-world user scenarios | End users, clients, product owners, or instructors | Is this ready for actual users to use? |

---

## 2. លម្អិតគោលការណ៍តេស្តទាំង ៤ (Detailed 4 Testing Concepts)

### Concept 1 — Unit Testing
- **និយមន័យ (Focus)**៖ ផ្តោតលើការតេស្តផ្នែកកូដតូចបំផុតដោយឯករាជ្យ (Single function, method, notifier, ឬ model class) ដោយផ្តាច់ចេញពី Database និង UI ទាំងស្រុង។
- **គោលបំណង (Goal)**៖ បញ្ជាក់ថា Logic ជាក់លាក់មួយផ្តល់លទ្ធផលត្រឹមត្រូវតាម Input ដែលបានកំណត់។
- **អ្នកអនុវត្ត (Who does it)**៖ Developers។
- **ឧទាហរណ៍ក្នុង `localbrand.`**៖
  - តេស្ត `CartNotifier` ដើម្បីបញ្ជាក់ថាការប្រើគូប៉ុង `WELCOME10` (10% OFF) លើទំនិញ `$50.00` ត្រឡប់លទ្ធផល `$45.00` និងគណនា Free Shipping ត្រឹមត្រូវ ដោយមិនចាំបាច់ភ្ជាប់ Database ឬ UI។
  - តេស្ត `AppConfig.resolveApiBaseUrl` និង `formatPrice` (USD ↔ KHR)។
- **ឯកសារតេស្តក្នុងគម្រោង**៖
  - `test/api_foundation_test.dart`
  - `test/auth_service_test.dart`
  - `test/cambodia_data_test.dart`
  - `test/cart_test.dart`
  - `test/orders_test.dart`
  - `test/profile_avatar_persistence_test.dart`

---

### Concept 2 — Integration Testing
- **និយមន័យ (Focus)**៖ ផ្តោតលើរបៀបដែល Module, Service, State Notifier, និង External Component (ដូចជា REST API ឬ Local Storage) ទំនាក់ទំនង និងធ្វើការជាមួយគ្នា។
- **គោលបំណង (Goal)**៖ ចាប់ឱ្យបាននូវកំហុស Interface Mismatch, API Contract ខុសគ្នា, ឬ Data-Flow Bugs រវាងផ្នែកដែលភ្ជាប់គ្នា។
- **អ្នកអនុវត្ត (Who does it)**៖ Developers ឬ QA Engineers។
- **ឧទាហរណ៍ក្នុង `localbrand.`**៖
  - ផ្ទៀងផ្ទាត់ថា `CheckoutScreen` ផ្ញើ Order Payload ត្រឹមត្រូវទៅ Backend REST API (`POST /api/orders`), ទទួល `KhqrPayload` មកបង្ហាញលើ `KhqrPaymentScreen`, និង Polling ផ្ទៀងផ្ទាត់ការបង់ប្រាក់។
  - ផ្ទៀងផ្ទាត់ JSON Contract នៃ `ProductRepository` ជាមួយ MongoDB `/api/products`, `GoRouter` Auth Guard, និង `CustomerProfileNotifier` Sync ជាមួយ `PATCH /api/auth/me`។
- **ឯកសារតេស្តក្នុងគម្រោង**៖
  - `test/mongodb_contract_test.dart`
  - `test/router_auth_guard_test.dart`
  - `test/catalog_test.dart`
  - `test/checkout_test.dart`
  - `test/khqr_payment_screen_test.dart`
  - `test/address_form_test.dart`
  - `test/payment_methods_test.dart`
  - `test/header_and_persistence_test.dart`

---

### Concept 3 — System Testing
- **និយមន័យ (Focus)**៖ វាយតម្លៃកម្មវិធីទាំងមូលដែលបានតភ្ជាប់ពេញលេញ (UI + State + Backend/Staging) ធៀបនឹងតម្រូវការបច្ចេកទេស និងមុខងារ (Functional, Security, Performance, & Responsive UI)។
- **គោលបំណង (Goal)**៖ ធានាថា End-to-End Workflows, សុវត្ថិភាព (2FA/Auth), ភាពធន់នឹង Render Cold Start, និង Responsive Layout ដំណើរការរលូនទូទាំងប្រព័ន្ធ។
- **អ្នកអនុវត្ត (Who does it)**៖ QA / Test Engineers។
- **ឧទាហរណ៍ក្នុង `localbrand.`**៖
  - ដើរតាមដំណើរការពេញលេញរបស់អ្នកប្រើ៖ `SplashScreen` (Render Warmup) → Login តាម `Continue with Google` → ស្វែងរកទំនិញក្នុង `Home/Shop` → បន្ថែមចូល `Cart` → ជ្រើសអាសយដ្ឋាន ៤ កម្រិត & VET Express → បង់ប្រាក់ `KHQR` → ពិនិត្យ `OrdersScreen` & `OrderDetailScreen`។
  - ពិនិត្យ Layout ទាំង Mobile និង Desktop WebApp មិនឱ្យមាន RenderFlex Overflow។
- **ឯកសារតេស្តក្នុងគម្រោង**៖
  - `test/splash_screen_test.dart`
  - `test/auth_screen_test.dart`
  - `test/home_redesign_test.dart`
  - `test/shop_redesign_test.dart`
  - `test/cart_redesign_test.dart`
  - `test/orders_redesign_test.dart`
  - `test/track_order_screen_test.dart`
  - `test/vouchers_screen_test.dart`
  - `test/security_screen_test.dart`
  - `test/notifications_screen_test.dart`
  - `test/edit_profile_avatar_test.dart`
  - `test/widget_test.dart`

---

### Concept 4 — User Acceptance Testing (UAT)
- **និយមន័យ (Focus)**៖ ដំណាក់កាលចុងក្រោយមុនពេល Launch/Demo ដែលកម្មវិធីពេញលេញត្រូវបានសាកល្បងពីទស្សនៈរបស់អ្នកប្រើប្រាស់ពិត ឬ Stakeholder។
- **គោលបំណង (Goal)**៖ ផ្ទៀងផ្ទាត់ភាពងាយស្រួលប្រើប្រាស់ (Usability), ការបកប្រែភាសាខ្មែរ/អង់គ្លេស, Business Rules, និងភាពរួចរាល់សម្រាប់ការប្រើប្រាស់ពិត ឬការបង្ហាញក្នុងថ្នាក់រៀន។
- **អ្នកអនុវត្ត (Who does it)**៖ End Users, Clients, Product Owners, ឬ Instructors (គ្រូបង្រៀន)។
- **ឧទាហរណ៍ និង Checklist សម្រាប់ `localbrand.` (Class Demo & APK UAT)**៖
  - **UAT-01 (Onboarding & Auth)**៖ បើកកម្មវិធីឃើញ Splash Screen រង់ចាំ Render, ចុច `Continue with Google` ចូលគណនីបានដោយមិនបាច់វាយ Form វែង។
  - **UAT-02 (Bilingual & Theme)**៖ ប្តូរភាសា `ខ្មែរ / EN`, រូបិយប័ណ្ណ `$ / ៛`, និង Light/Dark Mode ឃើញពាក្យខ្មែរត្រឹមត្រូវ ងាយស្រួលអាន។
  - **UAT-03 (Profile Persistence)**៖ បញ្ចូលរូបភាព Profile ថ្មី → Logout → បិទបើកកម្មវិធី → Login វិញ រូបភាពនៅតែរក្សាទុកដដែល។
  - **UAT-04 (Checkout & KHQR)**៖ ជ្រើសអាសយដ្ឋានកម្ពុជា (ខេត្ត→ស្រុក→ឃុំ→ភូមិ), ជ្រើស VET/J&T, បើក KHQR Ticket Card ស្អាត និងតាមដានការកុម្ម៉ង់ក្នុង `Orders`។
- **Interactive UAT Checklist & PDF Export**៖ បើក `docs/uat/uat-checklist.html` ក្នុង Browser ដើម្បីធីក `Pass/Fail/Blocked`, បន្ថែម Notes, និងចុច **Export PDF Report** (ក្រដាស A4 មានតារាងលទ្ធផល និងប្រអប់ Sign-Off)។

---

## 3. លក្ខណៈវិនិច្ឆ័យឆ្លងកាត់ (Exit Criteria)
- `dart format --output=none --set-exit-if-changed lib test` → **0 formatting changes**
- `flutter analyze --no-pub` → **No issues found!**
- `flutter test --no-pub` → **100% Automated Tests Pass (106 / 106)**
- **UAT Sign-off** → តេស្តលើ Android APK (`app-release.apk`) និង Flutter Web ដំណើរការរលូនគ្រប់ Scenario។
