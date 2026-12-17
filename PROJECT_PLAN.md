# Project Plan — `localbrand.` Flutter E-Commerce App (5 Weeks)

## 1. ព័ត៌មានទូទៅនៃគម្រោង (Project Overview)
- **ឈ្មោះគម្រោង**៖ `localbrand.` — Khmer Streetwear & Lifestyle E-Commerce Mobile App
- **រយៈពេលអភិវឌ្ឍន៍**៖ ៥ សប្តាហ៍ (5 Weeks)
- **បច្ចេកវិទ្យា**៖ Flutter, Dart, Riverpod, GoRouter, Dio, FlutterSecureStorage, Google Sign-In, Bakong KHQR
- **Backend & Database**៖ Node.js / Express + MongoDB (Hosted on Render)
- **គោលបំណង**៖ បង្កើតកម្មវិធីទិញទំនិញអនឡាញភាសាខ្មែរ/អង់គ្លេស (`ខ្មែរ / EN`) ដែលមានប្រព័ន្ធគណនី (Email & Google), ការស្វែងរកទំនិញ, កន្ត្រក, គូប៉ុង, អាសយដ្ឋានកម្ពុជា ៤ កម្រិត, ការទូទាត់តាម KHQR, និងការតាមដានការកុម្ម៉ង់។

---

## 2. តារាងសង្ខេបផែនការ ៥ សប្តាហ៍ (5-Week Roadmap)

| សប្តាហ៍ | ប្រធានបទ (Phase) | លទ្ធផលស្នូល (Key Deliverables) | ស្ថានភាព |
| :--- | :--- | :--- | :--- |
| **Week 1** | **Foundation & Architecture** | Feature-first structure, Light/Dark Theme, Dio `ApiClient`, `AppConfig`, `GoRouter` Auth Guard, 5-Tab `AppShell` | ✅ Completed |
| **Week 2** | **Splash, Auth & Profile Sync** | `SplashScreen` (Render Cold-Start Warmup), Email/Password + `Continue with Google`, `EditProfileScreen` + MongoDB Avatar Sync, `SecurityScreen` | ✅ Completed |
| **Week 3** | **Product Discovery & Engagement** | `HomeScreen` (Carousel, Flash Deals, Quick View), `ShopScreen` (Search, Sort, Color/Price Filter, Grid/List), `WishlistScreen`, `NotificationsScreen` | ✅ Completed |
| **Week 4** | **Cart, Vouchers, Checkout & KHQR** | `CartScreen`, `VouchersScreen`, 4-Level Cambodia Address (Offline Gazetteer), `CheckoutScreen` (VET/J&T), `KhqrPaymentScreen` (Polling + Success Sheet) | ✅ Completed |
| **Week 5** | **Orders, Testing & Release** | `OrdersScreen` & `OrderDetailScreen` (Timeline + Rating + Reorder), 4-Concept Testing (`106/106` pass), Release APK, GitHub & Wiki | ✅ Completed |

---

## 3. ផែនការលម្អិតប្រចាំសប្តាហ៍ (Weekly Breakdown)

### Week 1 — Foundation, Architecture & Core Setup
- **គោលបំណង**៖ រៀបចំគ្រឹះកូដឱ្យស្អាត ងាយស្រួលថែទាំ និងពង្រីកបន្ថែម។
- **កិច្ចការសំខាន់ៗ**៖
  1. រៀបចំរចនាសម្ព័ន្ធ Folder តាម Feature-first (`lib/core/` និង `lib/features/`)។
  2. កំណត់ `AppConfig` (`API_BASE_URL`, `GOOGLE_CLIENT_ID`, 60s Render Timeout, 3s KHQR Poll Interval)។
  3. បង្កើត `ApiClient` (Dio + JWT Bearer Interceptor + 401 Session Handling) និង `HealthService` (`GET /api/health`)។
  4. រចនា `AppTheme` (Light/Dark Mode, Kantumruy Pro + Inter Fonts) និង Global Providers (Language `km/en`, Currency `USD/KHR`)។
  5. កំណត់ `GoRouter` (`appRouterProvider`) ជាមួយ Auth Guard និង 5-Tab Bottom Navigation (`AppShell`)។
- **លទ្ធផលរំពឹងទុក**៖ កម្មវិធីអាច Switch Theme/Language, គ្រប់គ្រង Route Guard, និងភ្ជាប់ API Foundation បានត្រឹមត្រូវ។

### Week 2 — Splash Screen, Authentication & User Profile
- **គោលបំណង**៖ បង្កើតលំហូរចូលកម្មវិធីរលូន មានសុវត្ថិភាព និងរក្សាទុកព័ត៌មានអ្នកប្រើអចិន្ត្រៃយ៍។
- **កិច្ចការសំខាន់ៗ**៖
  1. បង្កើត `SplashScreen` ដែលដាស់ Render Backend (`GET /api/health`) ជាមួយ Smooth Progress Bar, Auto-Retry (3 ដង), `រំលង →`, និង `minDisplayDuration = 1600ms`។
  2. បង្កើត `AuthScreen` សម្រាប់ Sign In & Create Account (Email/Password + Password Strength Meter)។
  3. បន្ថែមប៊ូតុង **`Continue with Google`** ពេញជួរ (ប្រើ `google_sign_in` + `POST /api/auth/google` Auto-Login/Auto-Register)។
  4. បង្កើត `EditProfileScreen` (ជ្រើសរូបភាពពី Gallery/Camera/URL + Sync ទៅ MongoDB តាម `PATCH /api/auth/me` ដើម្បីរក្សាទុកទោះ Logout/Refresh) និង `SecurityScreen` (2FA, Change Password, Active Sessions)។
- **លទ្ធផលរំពឹងទុក**៖ អ្នកប្រើអាចចូលគណនីតាម Email ឬ Google ហើយរូបភាពប្រវត្តិរូបរក្សាទុកជាប់ក្នុង MongoDB ជានិច្ច។

### Week 3 — Product Discovery (Home, Shop, Wishlist & Notifications)
- **គោលបំណង**៖ ជួយឱ្យអតិថិជនរកមើល ស្វែងរក និងរក្សាទុកទំនិញបានងាយស្រួល និងរហ័ស។
- **កិច្ចការសំខាន់ៗ**៖
  1. `HomeScreen`៖ Branded Header (`localbrand.` + Notification Bell + Profile Avatar), Lookbook Carousel, Color-Coded Categories, Flash Deals Shelf, Style Mood Pills, និង Quick-View Size Picker។
  2. `ShopScreen`៖ Live Search, Sort Pill, Filter Sheet (Color Swatches + Max Price Slider), Grid/List View Toggle, និង Catalog Repository Sync ពី MongoDB។
  3. `WishlistScreen`៖ បន្ថែម/ដកទំនិញ (Red Heart Icon) ជាមួយ Scoped Persistence និង Add-to-Cart ភ្លាមៗ។
  4. `NotificationsScreen`៖ ក្បាលទំព័រ `72px`, Category Tabs, Unread Badge, Mark All Read, និង Real Alerts Feed។
- **លទ្ធផលរំពឹងទុក**៖ អេក្រង់ទំនិញទាំងអស់ទាញទិន្នន័យពិតពី Backend និងគាំទ្រការស្វែងរក/ចម្រោះគ្រប់ប្រភេទ។

### Week 4 — Cart, Vouchers, Cambodia Address, Checkout & KHQR Payment
- **គោលបំណង**៖ បញ្ចប់ដំណើរការទិញទំនិញ ពីកន្ត្រករហូតដល់ការទូទាត់ប្រាក់តាម KHQR។
- **កិច្ចការសំខាន់ៗ**៖
  1. `CartScreen`៖ Free-Shipping Progress Bar (`$50.00`), Circular Quantity Steppers, Promo Code (`WELCOME10`, `LOCAL20`), Order Summary, និង Cross-Sell Shelf។
  2. `VouchersScreen`៖ Perforated Coupon Tickets, Redeem Code, និង Claim VIP Bonus។
  3. `AddressesScreen` & `AddressFormScreen`៖ ប្រព័ន្ធជ្រើសអាសយដ្ឋានកម្ពុជា ៤ កម្រិត (`Province → District → Commune → Village`) ប្រើ `cambodia_gazetteer.json` Offline ១០០%។
  4. `CheckoutScreen` & `KhqrPaymentScreen`៖ ជ្រើសអាសយដ្ឋាន, ក្រុមហ៊ុនដឹកជញ្ជូន (VET Express / J&T Express), បង់ប្រាក់តាម Bakong KHQR (`KhqrTicketCard` ក្បាលក្រហម + Bank Quick-Launch + 3s Polling + `KhqrSuccessSheet`)។
- **លទ្ធផលរំពឹងទុក**៖ អតិថិជនអាចដាក់អាសយដ្ឋានកម្ពុជា បង្កើតការកុម្ម៉ង់ និងបង់ប្រាក់តាម KHQR ដោយរលូន។

### Week 5 — Orders Tracking, 4-Concept Testing & Release
- **គោលបំណង**៖ ធានាគុណភាពកម្មវិធី ១០០% មុនពេល Demo ក្នុងថ្នាក់ និងបង្ហោះកូដលើ GitHub។
- **កិច្ចការសំខាន់ៗ**៖
  1. `OrdersScreen`, `OrderDetailScreen`, និង `TrackOrderScreen`៖ Status Pills (`កំពុងដឹកជញ្ជូន`, `បានទទួល`, `បានបោះបង់`), Vertical Tracking Timeline, Confirm Received, Rating (`+50 BluePoints`), និង Reorder។
  2. អនុវត្តការធ្វើតេស្តតាម **4 Testing Concepts** (Unit, Widget, Integration/Contract, Resilience/Performance) សរុប **26 test files / 106 test cases**។
  3. ពិនិត្យ Code Quality (`dart format` + `flutter analyze --no-pub` → `No issues found!`)។
  4. Build Android Release APK (`app-release.apk`) និងរៀបចំ GitHub Repo, CI (`flutter_ci.yml`), `README.md`, និង Wiki។
- **លទ្ធផលរំពឹងទុក**៖ តេស្តទាំង ១០៦ ករណីជាប់ ១០០%, APK ដំណើរការល្អលើទូរស័ព្ទពិត និងត្រៀមរួចរាល់សម្រាប់ Demo ក្នុងថ្នាក់។

---

## 4. ការគ្រប់គ្រងហានិភ័យ (Risk & Mitigation)

| ហានិភ័យ (Risk) | ដំណោះស្រាយ (Mitigation) |
| :--- | :--- |
| Render Free Tier មាន Cold Start យឺត (៥–៤៥ វិនាទី) | `SplashScreen` ដាស់ `/api/health` មុនចូលកម្មវិធី, បន្ថែម Timeout 60s និងប៊ូតុង Retry/Skip |
| អ៊ីនធឺណិតយឺតពេលជ្រើសទីតាំងអាសយដ្ឋាន | ប្រើ Bundled Offline 4-Level Cambodia Gazetteer JSON |
| Bakong KHQR Polling អស់ Quota | កំណត់ `khqrPollInterval = 3s` និងឈប់ Poll ភ្លាមពេល Paid/Expired/Rate-limited |
| បាត់រូបភាព Profile ពេល Logout/Refresh | Sync `avatarUrl` ទៅ MongoDB (`PATCH /api/auth/me`) និង Restore ពី `BackendUser` |
