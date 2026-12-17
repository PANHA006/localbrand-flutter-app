# Test Plan — 4 Testing Concepts (`localbrand.` Flutter App)

ឯកសារនេះកំណត់ផែនការធ្វើតេស្តស្តង់ដារសម្រាប់កម្មវិធី Flutter **localbrand.** ដោយអនុវត្តតាម **គោលការណ៍តេស្តទាំង ៤ (4 Testing Concepts)** គ្របដណ្តប់លើ **២៦ ឯកសារតេស្ត (១០៦ ករណីតេស្ត)** ដើម្បីធានាភាពត្រឹមត្រូវនៃ Logic, UI/UX, API Integration, និងភាពធន់ក្នុងស្ថានភាពជាក់ស្តែង។

---

## 1. រចនាសម្ព័ន្ធគោលការណ៍តេស្តទាំង ៤ (Testing Pyramid & Strategy)

```mermaid
flowchart TB
    C4["4. Resilience, Cold-Start & Performance Testing (Render 60s, Offline Gazetteer, Responsive)"]
    C3["3. Integration & API Contract Testing (GoRouter Guard, MongoDB Schema, Checkout & Orders Flow)"]
    C2["2. Widget Testing (UI Rendering, Form Validation, Sheets, Theme & Language Toggle)"]
    C1["1. Unit Testing (Riverpod Notifiers, Models, AppConfig, Currency & Scoped Persistence)"]
    C1 --> C2 --> C3 --> C4
```

---

## 2. លម្អិតគោលការណ៍តេស្តទាំង ៤ (Detailed 4 Testing Concepts)

### Concept 1 — Unit Testing (ការតេស្ត Business Logic, Models & State)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ការគណនា, State Transitions, Data Serialization, URL Configuration, និង Local Storage ដោយឯករាជ្យពី UI និង Network។
- **ឧបករណ៍ (Tools)**៖ `flutter_test` (`test()`), `ProviderContainer`, `SharedPreferences.setMockInitialValues({})`។
- **វិសាលភាព (Scope)**៖
  - URL resolution (`AppConfig.resolveApiBaseUrl` សម្រាប់ Emulator, Desktop, Release)
  - Auth token lifecycle (`TokenStorage`, `AuthService.restoreSession`, `updateProfile`)
  - Cart math (Subtotal, quantity steppers, promo discount, `$50` free-shipping threshold)
  - Cambodia data & currency formatting (`USD ($)` ↔ `KHR (៛)`)
  - Profile avatar MongoDB sync & re-login restore (`CustomerProfileNotifier`)

### Concept 2 — Widget Testing (ការតេស្ត UI Components & User Interaction)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ថា Widget បង្ហាញត្រឹមត្រូវទាំងភាសាខ្មែរ/អង់គ្លេស និង Light/Dark Mode, Form Validation ដំណើរការ, Bottom Sheet/Dialog បើកបានត្រឹមត្រូវ, និងគ្មាន Layout Overflow។
- **ឧបករណ៍ (Tools)**៖ `testWidgets()`, `WidgetTester`, `pumpAndSettle()`, `tap()`, `enterText()`, `ensureVisible()`។
- **វិសាលភាព (Scope)**៖
  - `SplashScreen` (Brand Hero, Feature Pills, Gradient Progress Footer)
  - `AuthScreen` (Email/Password validation, Error SnackBar, Full-width `Continue with Google` button)
  - `HomeScreen` & `ShopScreen` (Hero Carousel, Flash Deals, Color Swatches, Red Heart, Grid/List Toggle)
  - `CartScreen`, `VouchersScreen`, `SecurityScreen`, `NotificationsScreen`, `EditProfileScreen`
  - `KhqrPaymentScreen` (`KhqrTicketCard`, Bank Quick-Launch Row, `KhqrSuccessSheet`)

### Concept 3 — Integration & API Contract Testing (ការតេស្តលំហូរឆ្លងទំព័រ & API Contract)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់លំហូរឆ្លងទំព័រ (End-to-End Navigation Flows) និងភាពត្រូវគ្នានៃ JSON Contract រវាង Flutter Models និង Express/MongoDB Backend។
- **ឧបករណ៍ (Tools)**៖ `GoRouter` (`appRouterProvider`), `ProviderScope` overrides, Fake/Mock Repositories & Services។
- **វិសាលភាព (Scope)**៖
  - Auth Guard redirects (Logged out → `/auth`, Login → `/`, `401 Unauthorized` → `/auth`, Single `GoRouter` instance)
  - MongoDB JSON schema compatibility (`/api/products`, `/api/orders`, `/api/auth/me`)
  - Checkout end-to-end flow (Saved Address → Carrier → KHQR/COD)
  - Orders lifecycle (`OrdersScreen` → `OrderDetailScreen` → `TrackOrderScreen`)
  - 4-Level Address Form & Card Form workflows

### Concept 4 — Resilience, Cold-Start & Performance Testing (ការតេស្តភាពធន់ និងល្បឿន)
- **គោលបំណង**៖ ផ្ទៀងផ្ទាត់ថាកម្មវិធីមិនគាំងឬបាត់បង់ទិន្នន័យពេល Render Server យឺត (Cold Start), ពេល Offline, ពេល Polling ត្រូវគោរព Bakong Quota, និងបង្ហាញស្អាតលើគ្រប់ទំហំអេក្រង់។
- **ឧបករណ៍ (Tools)**៖ `Completer<ApiHealth>` delay simulation, Unreachable service mocks, Bundled JSON offline loader, Multi-viewport widget tests។
- **វិសាលភាព (Scope)**៖
  - Render Cold-Start Warmup (~5s delay tolerance) + Auto-Retry (3 ដង) + `ព្យាយាមម្តងទៀត` / `បន្តចូលកម្មវិធី →`
  - `60s` API Timeout & `3s` KHQR Polling Interval (ការពារ Bakong Daily Quota)
  - Offline 4-Level Cambodia Gazetteer (`25` ខេត្ត/ក្រុង → ស្រុក/ខណ្ឌ → ឃុំ/សង្កាត់ → ភូមិ)
  - Scoped Persistence តាមគណនី User ពេល Refresh / Logout / Re-login
  - Responsive Mobile & Desktop WebApp layout (0 `RenderFlex` overflows)

---

## 3. តារាង Mapping ឯកសារតេស្តទាំង ២៦ (Complete Test Inventory)

| គោលការណ៍ (Concept) | ឯកសារតេស្ត (`test/*.dart`) | គោលដៅផ្ទៀងផ្ទាត់ |
| :--- | :--- | :--- |
| **1. Unit** | `api_foundation_test.dart` | `AppConfig` URL resolution, timeouts, poll interval |
| **1. Unit** | `auth_service_test.dart` | `AuthService` token storage & session restore |
| **1. Unit** | `cambodia_data_test.dart` | 25 provinces, carriers, USD/KHR formatters |
| **1. Unit** | `cart_test.dart` | Cart calculations & promo discount logic |
| **1. Unit** | `orders_test.dart` | Order model serialization & transitions |
| **1. Unit** | `profile_avatar_persistence_test.dart` | Avatar MongoDB sync & re-login restore |
| **2. Widget** | `splash_screen_test.dart` | Brand hero, progress footer, Render warmup UI |
| **2. Widget** | `auth_screen_test.dart` | Validation, error SnackBar, `Continue with Google` |
| **2. Widget** | `home_redesign_test.dart` | Carousel, categories, flash deals, size picker |
| **2. Widget** | `shop_redesign_test.dart` | Search/sort, color swatches, red heart, Grid/List |
| **2. Widget** | `cart_redesign_test.dart` | Free-shipping card, steppers, cross-sell |
| **2. Widget** | `khqr_payment_screen_test.dart` | `KhqrTicketCard`, Bakong header, `KhqrSuccessSheet` |
| **2. Widget** | `vouchers_screen_test.dart` | 72px header, redeem, VIP banner, tickets |
| **2. Widget** | `security_screen_test.dart` | 72px header, 2FA, password, sessions |
| **2. Widget** | `notifications_screen_test.dart` | 72px header, filter tabs, feed, mark all read |
| **2. Widget** | `edit_profile_avatar_test.dart` | Photo picker sheet, URL input, remove photo |
| **2. Widget** | `widget_test.dart` | 5-tab nav, lang/theme toggle, responsive layout |
| **3. Integration** | `router_auth_guard_test.dart` | Single `GoRouter` & login/logout/401 redirects |
| **3. Integration** | `mongodb_contract_test.dart` | JSON contract with Express/MongoDB backend |
| **3. Integration** | `catalog_test.dart` | Catalog loading in `LocalbrandApp` |
| **3. Integration** | `checkout_test.dart` | End-to-end checkout flow |
| **3. Integration** | `orders_redesign_test.dart` | `OrdersScreen` → `OrderDetailScreen` navigation |
| **3. Integration** | `track_order_screen_test.dart` | Order tracking search & timeline |
| **3. Integration** | `payment_methods_test.dart` | `PaymentMethodsScreen` & `CardFormScreen` |
| **3. Integration** | `address_form_test.dart` | `AddressFormScreen` label & 4-level pickers |
| **4. Resilience** | `header_and_persistence_test.dart` | Scoped persistence across sessions |

---

## 4. របៀបដំណើរការតេស្ត និងលក្ខណៈវិនិច្ឆ័យជោគជ័យ (Execution & Pass Criteria)

```powershell
cd d:\Desktop\localbrand\flutter_app
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

**លក្ខណៈវិនិច្ឆ័យជោគជ័យ (Pass Criteria)**៖
- ✅ `dart format` → 0 files needing formatting
- ✅ `flutter analyze --no-pub` → `No issues found!`
- ✅ `flutter test --no-pub` → `106 / 106` tests pass, 0 failures, 0 pending timers

---

⬅️ មុន៖ [[Week 5 — Orders, 4-Concept Testing & Release|Week-5-Orders-Testing-Release]] | 🏠 [[Home]] | បន្ទាប់៖ [[Test Results|Test-Results]] ➡️
