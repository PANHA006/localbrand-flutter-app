# Test Plan — `localbrand.` Flutter App (4 Testing Concepts)

ផែនការធ្វើតេស្តផ្លូវការសម្រាប់កម្មវិធី **`localbrand.` Flutter App** ដោយផ្អែកលើ **គោលការណ៍តេស្តទាំង ៤ (4 Testing Concepts)** គ្របដណ្តប់លើ **26 Test Files (106 Test Cases)**។

---

## 1. គោលការណ៍តេស្តទាំង ៤ (4 Testing Concepts)

| # | គោលការណ៍ (Concept) | គោលបំណង (Objective) | វិធីសាស្ត្រ & ឧបករណ៍ | ឯកសារតេស្តសំខាន់ៗ |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Unit Testing** | ផ្ទៀងផ្ទាត់ Business Logic, Riverpod Notifiers, Models, Config, Currency & Scoped Persistence | `flutter_test` (`test()`), `ProviderContainer`, Mock `SharedPreferences` | `api_foundation_test.dart`, `auth_service_test.dart`, `cambodia_data_test.dart`, `cart_test.dart`, `orders_test.dart`, `profile_avatar_persistence_test.dart` |
| **2** | **Widget Testing** | ផ្ទៀងផ្ទាត់ UI Rendering (ខ្មែរ/EN, Light/Dark), Form Validation, Bottom Sheets, និង Button Actions | `testWidgets()`, `WidgetTester`, `pumpAndSettle()`, `tap()`, `enterText()` | `splash_screen_test.dart`, `auth_screen_test.dart`, `home_redesign_test.dart`, `shop_redesign_test.dart`, `cart_redesign_test.dart`, `khqr_payment_screen_test.dart`, `vouchers_screen_test.dart`, `security_screen_test.dart`, `notifications_screen_test.dart`, `edit_profile_avatar_test.dart`, `widget_test.dart` |
| **3** | **Integration & API Contract Testing** | ផ្ទៀងផ្ទាត់ Navigation Flows (`GoRouter` Guard, Checkout, Orders) និង JSON Contract ជាមួយ MongoDB Backend | `GoRouter`, `ProviderScope` overrides, Contract JSON fixtures | `router_auth_guard_test.dart`, `mongodb_contract_test.dart`, `catalog_test.dart`, `checkout_test.dart`, `orders_redesign_test.dart`, `track_order_screen_test.dart`, `payment_methods_test.dart`, `address_form_test.dart` |
| **4** | **Resilience, Cold-Start & Performance Testing** | ផ្ទៀងផ្ទាត់ភាពធន់ពេល Render Cold Start (~5s), Offline 4-Level Gazetteer, 3s KHQR Quota, និង Responsive Layout | `Completer` delay simulation, Unreachable service mocks, Multi-viewport layout tests | `splash_screen_test.dart`, `api_foundation_test.dart`, `address_form_test.dart`, `header_and_persistence_test.dart`, `widget_test.dart` |

---

## 2. ការដំណើរការតេស្ត (Test Execution)

```powershell
cd d:\Desktop\localbrand\flutter_app
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

---

## 3. លទ្ធផលដែលបានផ្ទៀងផ្ទាត់ (Verified Results)
- **Formatting** (`dart format`): `Formatted 147 files (0 changed)` ✅
- **Static Analysis** (`flutter analyze --no-pub`): `No issues found!` ✅
- **Automated Tests** (`flutter test --no-pub`): **106 / 106 tests passed** (សូមមើលលម្អិតក្នុង [docs/wiki/Test-Results.md](docs/wiki/Test-Results.md)) ✅
