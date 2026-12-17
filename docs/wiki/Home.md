# `localbrand.` — Project Wiki Home

សូមស្វាគមន៍មកកាន់ឯកសារគម្រោងផ្លូវការសម្រាប់កម្មវិធីទូរស័ព្ទ **localbrand.** (Khmer Streetwear & Lifestyle E-Commerce App) ដែលត្រូវបានអភិវឌ្ឍដោយប្រើ **Flutter + Riverpod + GoRouter** ភ្ជាប់ជាមួយ **Node.js / Express + MongoDB** Backend និងប្រព័ន្ធទូទាត់ **Bakong KHQR**។

---

## 1. ទិដ្ឋភាពទូទៅនៃគម្រោង (Project Summary)

| ចំណុចសំខាន់ | ព័ត៌មានលម្អិត |
| :--- | :--- |
| **ឈ្មោះកម្មវិធី** | `localbrand.` (Cambodia Local Brand E-Commerce) |
| **Platform** | Android (APK), iOS, និង Flutter Web |
| **ភាសា & Theme** | ភាសាខ្មែរ / អង់គ្លេស (`ខ្មែរ / EN`), Light / Dark Mode, USD (`$`) / KHR (`៛`) |
| **State & Routing** | `flutter_riverpod` + `go_router` (Auth Guard) |
| **Authentication** | Email/Password + **Continue with Google** (Google OAuth 2.0 + JWT) |
| **Payments & Delivery** | **Bakong KHQR** (3s Live Polling), ABA/ACLEDA/Visa/COD, **VET Express & J&T Express** |
| **គុណភាពកូដ & តេស្ត** | `flutter analyze` → **0 issues**, `flutter test` → **106 / 106 passed** (26 test files) |

---

## 2. ស្ថាបត្យកម្មប្រព័ន្ធ (High-Level System Architecture)

```mermaid
flowchart TB
    User["Customer (Android APK / Web)"] --> App["Flutter App (Feature-First + Riverpod)"]
    App -->|"GET /api/health (Cold-Start Warmup)"| API["Express Backend (Render / Local)"]
    App -->|"Google OAuth 2.0"| Google["Google Sign-In"]
    Google -->|"idToken / accessToken"| API
    App -->|"JWT Bearer REST API"| API
    API --> DB[("MongoDB Atlas")]
    API --> Bakong["Bakong KHQR Verification"]
```

---

## 3. ផែនការអភិវឌ្ឍន៍ ៥ សប្តាហ៍ (5-Week Project Plan)

ចុចលើសប្តាហ៍នីមួយៗខាងក្រោមដើម្បីអានព័ត៌មានលម្អិត កាលវិភាគប្រចាំថ្ងៃ និងលទ្ធផលតេស្ត៖

| សប្តាហ៍ | ទំព័រ Wiki | គោលដៅ និងលទ្ធផលស្នូល |
| :--- | :--- | :--- |
| **Week 1** | [[Week 1 — Foundation & Architecture|Week-1-Foundation-Architecture]] | Feature-First Structure, `AppConfig` (60s Render Timeout), `ApiClient` (Dio + JWT + 401 Handler), Light/Dark Theme, `GoRouter` Auth Guard, 5-Tab `AppShell` |
| **Week 2** | [[Week 2 — Auth, Splash & Profile|Week-2-Auth-Splash-Profile]] | `SplashScreen` (Render Warmup), Email/Password + **`Continue with Google`**, `EditProfileScreen` (Avatar Upload + MongoDB Sync), `SecurityScreen` (2FA) |
| **Week 3** | [[Week 3 — Discovery (Home, Shop, Wishlist)|Week-3-Discovery-Home-Shop-Wishlist]] | `HomeScreen` (Carousel, Flash Deals, Quick View), `ShopScreen` (Search, Sort, Color/Price Filter, Grid/List), `WishlistScreen`, `NotificationsScreen` |
| **Week 4** | [[Week 4 — Cart, Vouchers, Checkout & KHQR|Week-4-Cart-Vouchers-Checkout-KHQR]] | `CartScreen`, `VouchersScreen`, 4-Level Offline Cambodia Address, `PaymentMethodsScreen`, `CheckoutScreen` (VET/J&T), `KhqrPaymentScreen` (`KhqrTicketCard` + `KhqrSuccessSheet`) |
| **Week 5** | [[Week 5 — Orders, 4-Concept Testing & Release|Week-5-Orders-Testing-Release]] | `OrdersScreen`, `OrderDetailScreen`, `TrackOrderScreen`, Modular Refactoring, 4-Concept Testing (`106/106` pass), Release APK, GitHub CI & Docs |

---

## 4. ផែនការធ្វើតេស្ត និងលទ្ធផល (Quality Assurance)

- **[[Test Plan (4 Testing Concepts)|Test-Plan-4-Concepts]]** — ផែនការធ្វើតេស្តទាំង ៤ គោលការណ៍៖
  1. **Unit Testing** (Models, Config, Riverpod Notifiers, Persistence)
  2. **Widget Testing** (UI, Validation, Theme/Locale, Bottom Sheets)
  3. **Integration & API Contract Testing** (`GoRouter` Redirects, MongoDB JSON Contract, Checkout/Orders Flows)
  4. **Resilience, Cold-Start & Performance Testing** (Render ~5s Cold Start, 60s Timeout, 3s Bakong Quota, Offline 4-Level Gazetteer, Responsive Layout)
- **[[Test Results|Test-Results]]** — កំណត់ត្រាលទ្ធផល Run ពិតប្រាកដ (`dart format`, `flutter analyze`, និង `106/106` tests across 26 files)។

---

## 5. ឯកសារសំខាន់ៗក្នុង Repository
- **`README.md`** — ការណែនាំអំពីគម្រោង, ការដំឡើង, របៀប Run & Build Release APK
- **`PROJECT_PLAN.md`** — ឯកសារផែនការគម្រោង ៥ សប្តាហ៍ និងការគ្រប់គ្រងហានិភ័យ
- **`.github/workflows/flutter_ci.yml`** — GitHub Actions CI សម្រាប់ពិនិត្យ Format, Analyze, និង Tests ស្វ័យប្រវត្តិ
