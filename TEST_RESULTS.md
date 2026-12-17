# Test Results Report — `localbrand.` Flutter App

**កាលបរិច្ឆេទផ្ទៀងផ្ទាត់ (Verification Date)**៖ 2026-12-17  
**គម្រោង**៖ `localbrand.` — Khmer Streetwear & Lifestyle E-Commerce App (`flutter_app`)  
**គោលការណ៍តេស្ត**៖ 4 Testing Concepts (Unit Testing, Integration Testing, System Testing, User Acceptance Testing)

---

## 1. សង្ខេបលទ្ធផលត្រួតពិនិត្យ (Executive Summary)

| ការត្រួតពិនិត្យ (Check) | Command / Tool | លទ្ធផលពិត (Observed Output) | ស្ថានភាព |
| :--- | :--- | :--- | :--- |
| **Code Formatting** | `dart format --output=none --set-exit-if-changed lib test` | `Formatted 147 files (0 changed) in 1.28 seconds` | ✅ PASS |
| **Static Analysis** | `flutter analyze --no-pub` | `No issues found! (ran in 2.9s)` | ✅ PASS |
| **Automated Tests** | `flutter test --no-pub --reporter expanded` | `106 / 106 tests passed (00:30)` across **26 test files** | ✅ PASS |
| **Android APK Build** | `flutter build apk --debug` (`GOOGLE_CLIENT_ID` + Render URL) | `Built build\app\outputs\flutter-apk\app-debug.apk` | ✅ PASS |

---

## 2. លទ្ធផលលម្អិតតាមគោលការណ៍ទាំង ៤ (Results by 4 Testing Concepts)

### 2.1 Unit Testing (Single Function / Class / Notifier)
*Scope: Logic & State isolation without UI or database.*

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/api_foundation_test.dart` | `AppConfig` HTTPS fallback, 60s Render timeout, 3s KHQR poll quota, debug URLs | ✅ PASS |
| `test/auth_service_test.dart` | `AuthService` token storage, sign-in, session restore | ✅ PASS |
| `test/cambodia_data_test.dart` | 25 provinces, carriers (VET / J&T), USD (`$`) & KHR (`៛`) formatting | ✅ PASS |
| `test/cart_test.dart` | Cart add, remove, quantity update, subtotal & promo calculation | ✅ PASS |
| `test/orders_test.dart` | Order model serialization & status transitions | ✅ PASS |
| `test/profile_avatar_persistence_test.dart` | `CustomerProfileNotifier` MongoDB avatar sync & re-login restore | ✅ PASS |

### 2.2 Integration Testing (Connected Modules, Storage & API Contracts)
*Scope: Communication between modules, local persistence, GoRouter, and REST APIs.*

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/mongodb_contract_test.dart` | JSON contract compatibility with Express/MongoDB backend | ✅ PASS |
| `test/router_auth_guard_test.dart` | Single `GoRouter` instance & redirects on login, logout, and 401 | ✅ PASS |
| `test/catalog_test.dart` | Product catalog stream & `LocalbrandApp` rendering | ✅ PASS |
| `test/checkout_test.dart` | Checkout payload flow (address, carrier, payment method) | ✅ PASS |
| `test/khqr_payment_screen_test.dart` | `KhqrTicketCard`, 3s polling integration, `បង់ប្រាក់ជោគជ័យ!` sheet | ✅ PASS |
| `test/address_form_test.dart` | `AddressFormScreen` + Offline 4-level `CambodiaGeoRepository` | ✅ PASS |
| `test/payment_methods_test.dart` | `PaymentMethodsScreen` (KHQR, ABA, ACLEDA) & `CardFormScreen` | ✅ PASS |
| `test/header_and_persistence_test.dart` | Header consistency & Scoped Persistence across user sessions | ✅ PASS |

### 2.3 System Testing (End-to-End Workflows, UI & Responsive Layout)
*Scope: Complete integrated app behavior, security, cold-start resilience, and UI.*

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/splash_screen_test.dart` | Brand Hero, Render cold-start wait (~5s), offline Retry & Continue | ✅ PASS |
| `test/auth_screen_test.dart` | Form validation, login error, `Continue with Google` (no Apple/Meta) | ✅ PASS |
| `test/home_redesign_test.dart` | Hero carousel, categories, flash deals, mood pills, size picker | ✅ PASS |
| `test/shop_redesign_test.dart` | Search + sort, lookbook, color swatches, red heart, Grid/List | ✅ PASS |
| `test/cart_redesign_test.dart` | Free-shipping progress card, circular steppers, cross-sell | ✅ PASS |
| `test/orders_redesign_test.dart` | `OrdersScreen` → `OrderDetailScreen` navigation & timeline | ✅ PASS |
| `test/track_order_screen_test.dart` | Order tracking search & vertical timeline display | ✅ PASS |
| `test/vouchers_screen_test.dart` | `72px` header, redeem code, VIP banner, coupon tickets | ✅ PASS |
| `test/security_screen_test.dart` | `72px` header, 2FA, password, sessions, delete account card | ✅ PASS |
| `test/notifications_screen_test.dart` | `72px` header, filters, alert feed, mark all read | ✅ PASS |
| `test/edit_profile_avatar_test.dart` | Profile photo picker sheet, URL input & remove photo | ✅ PASS |
| `test/widget_test.dart` | Mobile 5-tab navigation, lang/theme toggle, Desktop WebApp layout | ✅ PASS |

### 2.4 User Acceptance Testing (UAT — Real Scenarios & Class Demo)
*Scope: End-user / Instructor verification and PDF sign-off.*

| UAT ID | សេណារីយ៉ូ (Scenario) | ស្ថានភាព |
| :--- | :--- | :--- |
| **UAT-01** | Splash Screen & Render Cold-Start Warmup + `រំលង →` | ✅ Verified |
| **UAT-02** | Email Sign In & Registration with Password Strength Meter | ✅ Verified |
| **UAT-03** | `Continue with Google` (Auto-Login & Auto-Register) | ✅ Verified |
| **UAT-04** | Profile Photo Upload + Logout/Refresh Persistence (`PATCH /api/auth/me`) | ✅ Verified |
| **UAT-05** | Bilingual (`ខ្មែរ / EN`), Currency (`$ / ៛`), Light/Dark Mode | ✅ Verified |
| **UAT-06** | Home/Shop Discovery, Wishlist, Cart, Vouchers, 4-Level Address | ✅ Verified |
| **UAT-07** | Checkout (VET/J&T) → Bakong KHQR Ticket → `KhqrSuccessSheet` → Orders Tracking | ✅ Verified |

> **Exportable UAT PDF Checklist**: បើក [`docs/uat/uat-checklist.html`](docs/uat/uat-checklist.html) ក្នុង Browser ដើម្បីធីកលទ្ធផល UAT ទាំង ១៦ ករណី (`UAT-01` – `UAT-16`) និងចុច **Export PDF Report** (A4 PDF មានហត្ថលេខា Sign-Off)។

---

## 3. សេចក្តីសន្និដ្ឋាន (Conclusion)
កម្មវិធី **`localbrand.`** (`flutter_app`) បានឆ្លងកាត់ការត្រួតពិនិត្យ Formatting, Static Analysis (`0 issues`), Automated Test Suite (`106/106 passed`), និង Android APK Build ដោយជោគជ័យ ១០០% ហើយរួចរាល់សម្រាប់ការ Demo ក្នុងថ្នាក់រៀន និងការប្រើប្រាស់ពិត។
