# Test Results — `localbrand.` Flutter App

កំណត់ត្រាលទ្ធផលតេស្តជាក់ស្តែង (Verified **2026-12-17**) ដោយរៀបចំតាម **គោលការណ៍តេស្តទាំង ៤ កម្រិត (Unit, Integration, System, UAT)**។

---

## 1. សង្ខេបលទ្ធផល (Execution Summary)

| ការត្រួតពិនិត្យ (Check) | Command | លទ្ធផល (Result) | ស្ថានភាព |
| :--- | :--- | :--- | :--- |
| **Code Formatting** | `dart format --output=none --set-exit-if-changed lib test` | `Formatted 147 files (0 changed)` | ✅ PASS |
| **Static Analysis** | `flutter analyze --no-pub` | `No issues found! (ran in 2.9s)` | ✅ PASS |
| **Automated Test Suite** | `flutter test --no-pub --reporter expanded` | `106 / 106 tests passed (00:30)` | ✅ PASS |
| **Android APK Build** | `flutter build apk --debug` (with `GOOGLE_CLIENT_ID` + Render URL) | `Built build\app\outputs\flutter-apk\app-debug.apk` | ✅ PASS |

---

## 2. លទ្ធផលលម្អិតតាមគោលការណ៍ទាំង ៤ (Results by 4 Testing Concepts)

### 1. Unit Testing (Single Function / Class / Notifier)
| Test File | អ្វីដែលបានតេស្ត | លទ្ធផល |
| :--- | :--- | :--- |
| `test/api_foundation_test.dart` | `AppConfig` HTTPS fallback, Render 60s timeout, KHQR 3s poll interval | ✅ PASS |
| `test/auth_service_test.dart` | `AuthService` token persistence, sign-in, session restore | ✅ PASS |
| `test/cambodia_data_test.dart` | 25 provinces, carriers (VET/J&T), USD/KHR currency formatters | ✅ PASS |
| `test/cart_test.dart` | Cart add/remove/quantity/subtotal/promo calculations | ✅ PASS |
| `test/orders_test.dart` | Order model serialization & status transitions | ✅ PASS |
| `test/profile_avatar_persistence_test.dart` | `CustomerProfileNotifier` MongoDB avatar sync & re-login restore | ✅ PASS |

### 2. Integration Testing (Connected Modules, Storage & API Contracts)
| Test File | អ្វីដែលបានតេស្ត | លទ្ធផល |
| :--- | :--- | :--- |
| `test/mongodb_contract_test.dart` | JSON contract compatibility with Express/MongoDB backend | ✅ PASS |
| `test/router_auth_guard_test.dart` | Single `GoRouter` instance & redirects on login/logout/401 | ✅ PASS |
| `test/catalog_test.dart` | Product catalog stream & `LocalbrandApp` integration | ✅ PASS |
| `test/checkout_test.dart` | Checkout flow (saved address, carrier, payment payload) | ✅ PASS |
| `test/khqr_payment_screen_test.dart` | `KhqrTicketCard`, 3s polling integration, `បង់ប្រាក់ជោគជ័យ!` sheet | ✅ PASS |
| `test/address_form_test.dart` | `AddressFormScreen` + Offline 4-level `CambodiaGeoRepository` | ✅ PASS |
| `test/payment_methods_test.dart` | `PaymentMethodsScreen` (KHQR, ABA, ACLEDA) & `CardFormScreen` | ✅ PASS |
| `test/header_and_persistence_test.dart` | Header consistency & Scoped Persistence across user sessions | ✅ PASS |

### 3. System Testing (End-to-End Workflows, UI & Responsive Layout)
| Test File | អ្វីដែលបានតេស្ត | លទ្ធផល |
| :--- | :--- | :--- |
| `test/splash_screen_test.dart` | Brand Hero, Render cold-start wait (~5s), offline Retry & Continue | ✅ PASS |
| `test/auth_screen_test.dart` | Form validation, login error, `Continue with Google` (no Apple/Meta) | ✅ PASS |
| `test/home_redesign_test.dart` | Hero carousel, categories, flash deals, mood pills, size picker | ✅ PASS |
| `test/shop_redesign_test.dart` | Search + sort, lookbook, color swatches, red heart, Grid/List | ✅ PASS |
| `test/cart_redesign_test.dart` | Free-shipping progress card, circular steppers, cross-sell | ✅ PASS |
| `test/orders_redesign_test.dart` | `OrdersScreen` → `OrderDetailScreen` navigation & timeline | ✅ PASS |
| `test/track_order_screen_test.dart` | Order tracking search & vertical timeline display | ✅ PASS |
| `test/vouchers_screen_test.dart` | `72px` header, redeem code, VIP banner, coupon tickets | ✅ PASS |
| `test/security_screen_test.dart` | `72px` header, 2FA, password, sessions, delete card | ✅ PASS |
| `test/notifications_screen_test.dart` | `72px` header, filters, alert feed, mark all read | ✅ PASS |
| `test/edit_profile_avatar_test.dart` | Profile photo picker sheet, URL input & remove photo | ✅ PASS |
| `test/widget_test.dart` | Mobile 5-tab navigation, lang/theme toggle, Desktop WebApp layout | ✅ PASS |

### 4. User Acceptance Testing (UAT — Real Scenarios & Class Demo)
| UAT ID | សេណារីយ៉ូ (Scenario) | លទ្ធផលរំពឹងទុក & ស្ថានភាព |
| :--- | :--- | :--- |
| **UAT-01** | បើក App ដំបូង → Splash Screen → ចូលគណនីតាម `Continue with Google` | ✅ Verified on Web & Android OAuth setup |
| **UAT-02** | ប្តូរភាសា `ខ្មែរ / EN`, រូបិយប័ណ្ណ `$ / ៛`, និង Light/Dark Mode | ✅ Verified in `widget_test.dart` & UI |
| **UAT-03** | ប្តូររូបភាព Profile → Logout → Refresh → Login វិញ | ✅ Verified via `PATCH /api/auth/me` & `profile_avatar_persistence_test.dart` |
| **UAT-04** | បញ្ជាទិញពេញលេញ៖ Cart → 4-Level Address → VET/J&T → KHQR → Track Order | ✅ Ready for Class Demo |

> **Interactive UAT Checklist & PDF Export**: បើក `docs/uat/uat-checklist.html` ក្នុង Browser ដើម្បីធីកលទ្ធផល UAT ទាំង ១៦ ករណី និងចុច **Export PDF Report** ជាឯកសារ A4 PDF ផ្លូវការ។
