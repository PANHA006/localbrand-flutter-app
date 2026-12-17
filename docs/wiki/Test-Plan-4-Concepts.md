# Test Plan — 4 Testing Concepts (`localbrand.` Flutter App)

ឯកសារនេះកំណត់ផែនការធ្វើតេស្តផ្លូវការសម្រាប់កម្មវិធី Flutter **localbrand.** ដោយផ្អែកលើ **គោលការណ៍តេស្តទាំង ៤ (4 Testing Concepts)** ដើម្បីធានាភាពត្រឹមត្រូវនៃ Logic, គុណភាព UI/UX, ភាពត្រូវគ្នាជាមួយ Backend API, និងភាពធន់ក្នុងស្ថានភាពជាក់ស្តែង (Render Cold Start & Offline)។

---

## 1. ស្ថាបត្យកម្មយុទ្ធសាស្ត្រតេស្ត ៤ គោលការណ៍ (4-Concept Testing Strategy)

```mermaid
flowchart TB
    C1["1. Unit Testing (Logic, Models, Config, Notifiers)"] --> C2["2. Widget Testing (UI, Forms, Theme, Sheets)"]
    C2 --> C3["3. Integration & API Contract Testing (GoRouter, Flows, JSON)"]
    C3 --> C4["4. Resilience, Cold-Start & Performance Testing (Render, Offline, Quota, Responsive)"]
```

| គោលការណ៍ (Concept) | ចំនួន Test Files | គោលដៅសំខាន់ | ឧបករណ៍ / បច្ចេកទេស |
| :--- | :---: | :--- | :--- |
| **1. Unit Testing** | 6 files | Business Logic, State, Config, Persistence | `test(...)`, `ProviderContainer`, `SharedPreferences.setMockInitialValues` |
| **2. Widget Testing** | 11 files | UI Rendering, Validation, Interactions, Overflow | `testWidgets(...)`, `WidgetTester`, `find`, `tap`, `enterText` |
| **3. Integration & Contract** | 8 files | Cross-screen Navigation, Auth Guard, JSON Schema | `GoRouter`, Fake Services, Contract Assertions |
| **4. Resilience & Performance** | 5 files *(cross-cutting)* | Render Cold Start, Offline Gazetteer, KHQR Quota, Responsive | `Completer` delay simulation, Unreachable mocks, Multi-viewport |

---

## 2. លម្អិតគោលការណ៍តេស្តទាំង ៤ (Detailed 4 Concepts)

### Concept 1 — Unit Testing (ការតេស្ត Logic, Models & State)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ថារាល់ Function, Model Serialization, URL Resolution, និង Riverpod State Notifiers ដំណើរការត្រឹមត្រូវដោយមិនពឹងផ្អែកលើ UI ឬ Network។
- **ករណីតេស្ត និងឯកសារ (`test/`)**៖
  1. `test/api_foundation_test.dart` — ផ្ទៀងផ្ទាត់ `AppConfig.resolveApiBaseUrl` (Debug local vs Release HTTPS Render), `connectTimeout = 60s`, និង `khqrPollInterval = 3s`។
  2. `test/auth_service_test.dart` — ផ្ទៀងផ្ទាត់ `AuthService` sign-in, token persistence ក្នុង `TokenStorage`, និង `restoreSession`។
  3. `test/cambodia_data_test.dart` — ផ្ទៀងផ្ទាត់បញ្ជីខេត្ត/ក្រុង ២៥, ក្រុមហ៊ុនដឹកជញ្ជូន (VET / J&T), និងការបម្លែង USD ↔ KHR (`4,100 ៛`)។
  4. `test/cart_test.dart` — ផ្ទៀងផ្ទាត់ `CartNotifier` (add, remove, increment, decrement, subtotal, promo discount)។
  5. `test/orders_test.dart` — ផ្ទៀងផ្ទាត់ `OrderModel` parsing, status transitions និង total calculations។
  6. `test/profile_avatar_persistence_test.dart` — ផ្ទៀងផ្ទាត់ `CustomerProfileNotifier.save()` Sync `avatarUrl` ទៅ Backend និងស្តាររូបភាពឡើងវិញពី `BackendUser` ក្រោយ Logout/Refresh។

### Concept 2 — Widget Testing (ការតេស្ត UI Components & User Interactions)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ថា UI Widget បង្ហាញត្រឹមត្រូវទាំងភាសាខ្មែរ/អង់គ្លេស, Light/Dark Theme, Form Validation, Interactive Bottom Sheets, និងគ្មាន Overflow។
- **ករណីតេស្ត និងឯកសារ (`test/`)**៖
  1. `test/splash_screen_test.dart` — បង្ហាញ `SplashBrandHero`, Feature Pills, `SplashLoadingFooter`, និង SSL Footer។
  2. `test/auth_screen_test.dart` — Form validation, Error SnackBar, និងប៊ូតុងពេញជួរ `Continue with Google` (គ្មាន Apple/Meta)។
  3. `test/home_redesign_test.dart` — Hero Carousel, Color-Coded Categories, Flash Deals, Mood Pills, និង Size Picker។
  4. `test/shop_redesign_test.dart` — Search + Sort, Lookbook, Color Swatches, Red Heart, និង Grid/List View Toggle។
  5. `test/cart_redesign_test.dart` — Free-Shipping Progress Card, Circular Steppers, និង Cross-Sell Shelf។
  6. `test/khqr_payment_screen_test.dart` — `KhqrTicketCard` (Bakong Red Header), Bank Buttons (`ABA`), Polling State, និង `KhqrSuccessSheet` (`បង់ប្រាក់ជោគជ័យ!`)។
  7. `test/vouchers_screen_test.dart` — `72px` Header, Redeem Code, VIP Banner, និង Perforated Coupon Tickets។
  8. `test/security_screen_test.dart` — `72px` Header, 2FA Toggles, Password Sheet, Active Sessions, និង Delete Account Card។
  9. `test/notifications_screen_test.dart` — `72px` Header, Category Filters, Alert Feed, និង Mark All Read។
  10. `test/edit_profile_avatar_test.dart` — Photo Picker Sheet, URL Input, និងការលុបរូបភាពប្រវត្តិរូប។
  11. `test/widget_test.dart` — 5-Tab Bottom Navigation (`Home`, `Shop`, `Bag`, `Wishlist`, `Settings`) និង Language/Theme Toggle។

### Concept 3 — Integration & API Contract Testing (ការតេស្តលំហូរ និង JSON Contract)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ការតភ្ជាប់ឆ្លងទំព័រ (End-to-End Navigation Flows), Auth Guard Redirects, និងភាពត្រូវគ្នានៃ JSON Contract រវាង Flutter និង Express/MongoDB Backend។
- **ករណីតេស្ត និងឯកសារ (`test/`)**៖
  1. `test/router_auth_guard_test.dart` — Single `GoRouter` Instance (`appRouterProvider`) និង Redirect ពេល Login, Logout, និង `401 Unauthorized`។
  2. `test/mongodb_contract_test.dart` — ផ្ទៀងផ្ទាត់ JSON Contract នៃ Products/Orders ពី MongoDB Backend។
  3. `test/catalog_test.dart` — ផ្ទៀងផ្ទាត់ `catalogProvider` stream និង `LocalbrandApp` rendering។
  4. `test/checkout_test.dart` — លំហូរ Checkout (Address, VET/J&T Carrier, KHQR/COD Payment)។
  5. `test/orders_redesign_test.dart` — Navigation ពី `OrdersScreen` → `OrderDetailScreen` ពេលចុច Track។
  6. `test/track_order_screen_test.dart` — ស្វែងរកលេខកុម្ម៉ង់ និងបង្ហាញ Tracking Timeline។
  7. `test/payment_methods_test.dart` — `PaymentMethodsScreen` (KHQR, ABA, ACLEDA, PCI Notice) → `CardFormScreen`។
  8. `test/address_form_test.dart` — `AddressFormScreen` custom label input និង 4-level cascading pickers។

### Concept 4 — Resilience, Cold-Start & Performance Testing (ការតេស្តភាពធន់ និងល្បឿន)
- **គោលបំណង**៖ ធានាថាកម្មវិធីដំណើរការរលូន និងមិនគាំងនៅពេល Server យឺត (Render Cold Start), ពេលគ្មានអ៊ីនធឺណិត, ពេល Polling ត្រូវគោរព API Quota, និងនៅលើទំហំអេក្រង់ខុសៗគ្នា។
- **ករណីតេស្តសំខាន់ៗ**៖
  1. **Render Cold-Start Warmup (`test/splash_screen_test.dart`)** — ប្រើ `Completer<ApiHealth>` ពន្យារពេល ~5 វិនាទី ដើម្បីផ្ទៀងផ្ទាត់ថា `SplashScreen` រង់ចាំ Server ដោយមិនទាន់ចាកចេញមុន និងបង្ហាញ `ព្យាយាមម្តងទៀត` / `បន្តចូលកម្មវិធី →` ពេល Server មិនឆ្លើយតប។
  2. **Timeouts & Bakong Quota (`test/api_foundation_test.dart`)** — ផ្ទៀងផ្ទាត់ Timeout `60s` និងចន្លោះពេល Poll `3s` ដើម្បីការពារ Daily Quota។
  3. **Offline 4-Level Gazetteer (`test/address_form_test.dart`)** — ផ្ទៀងផ្ទាត់ការផ្ទុកខេត្ត ២៥ និងស្រុក/ឃុំ/ភូមិ ពី `cambodia_gazetteer.json` ដោយមិនប្រើអ៊ីនធឺណិត។
  4. **Scoped Persistence (`test/header_and_persistence_test.dart`, `test/profile_avatar_persistence_test.dart`)** — ផ្ទៀងផ្ទាត់ថាទិន្នន័យ User (Address, Cards, Avatar) មិនបាត់បង់ពេល Refresh/Logout/Login វិញ។
  5. **Responsive Multi-Viewport (`test/widget_test.dart`)** — តេស្តទាំង Mobile Viewport និង Desktop WebApp Layout ដោយគ្មាន RenderFlex Overflow។

---

## 3. បរិយាកាស និងលក្ខខណ្ឌតេស្ត (Test Environment & Pass Criteria)

### បរិយាកាសតេស្ត (Test Environment)
- **Framework**: `flutter_test` (Flutter SDK stable, Dart `^3.14.2`)
- **Mocking & Isolation**:
  - `SharedPreferences.setMockInitialValues({})` សម្រាប់ Local Storage
  - Fake / Recording Services (`_FakeAuthService`, `_DelayedHealthService`, `_FakeCheckoutService`) ជៀសវាងការហៅ Production DB ផ្ទាល់
  - `ProviderScope` overrides សម្រាប់ Riverpod Dependency Injection
- **CI Automation**: `.github/workflows/flutter_ci.yml` រត់រាល់ពេល Push និង Pull Request លើ Branch `main`

### របៀបដំណើរការតេស្ត (Commands)
```powershell
cd d:\Desktop\localbrand\flutter_app
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

### លក្ខណៈវិនិច្ឆ័យជោគជ័យ (Exit / Pass Criteria)
- ✅ **Formatting**: `0` formatting differences across all Dart files (`lib/` and `test/`)
- ✅ **Static Analysis**: `No issues found!` (`flutter analyze --no-pub`)
- ✅ **Automated Tests**: `106 / 106` test cases pass (`100%`), `0` skipped, `0` pending timers

---

⬅️ មុន៖ [[Week 5 — Orders, 4-Concept Testing & Release|Week-5-Orders-Testing-Release]] | 🏠 [[Home]] | បន្ទាប់៖ [[Test Results|Test-Results]] ➡️
