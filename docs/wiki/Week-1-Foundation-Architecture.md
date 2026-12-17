# Week 1 — Project Planning, Architecture & Core Foundation

**គោលដៅប្រចាំសប្តាហ៍ (Weekly Goal)**៖ រៀបចំគ្រឹះស្ថាបត្យកម្មកូដ (Feature-First Architecture), ការកំណត់ Configuration & API Client (Dio + JWT), ប្រព័ន្ធ Theme ពីរពណ៌ (Light/Dark + ភាសាខ្មែរ/អង់គ្លេស), និងប្រព័ន្ធ Navigation (`GoRouter`) ឱ្យរឹងមាំមុនចាប់ផ្តើមអភិវឌ្ឍមុខងារនីមួយៗ។

---

## 1. រចនាសម្ព័ន្ធគម្រោង (Feature-First Architecture)

ការបំបែក Folder តាមមុខងារជួយឱ្យកូដងាយស្រួលអាន ងាយស្រួលថែទាំ និងបំបែកស្រទាប់ UI, State Management (Riverpod), និង Data/API ដាច់ពីគ្នា៖

```text
lib/
├── main.dart                     # ចំណុចចាប់ផ្តើម (ProviderScope + LocalbrandApp)
├── app.dart                      # MaterialApp.router + ThemeMode + Splash overlay
├── core/                         # មូលដ្ឋានប្រើរួមទូទាំងកម្មវិធី
│   ├── api/                      # ApiClient (Dio), ApiException, HealthService
│   ├── auth/                     # AuthService, TokenStorage, SessionEvents, UserScope
│   ├── config/                   # AppConfig (API_BASE_URL, GOOGLE_CLIENT_ID, Timeouts)
│   ├── constants/                # Cambodia Provinces, Carriers, Payment Methods, Currency
│   ├── controllers/              # LocaleController (km/en), ThemeController (light/dark)
│   ├── providers/                # Global providers & AppSettings
│   ├── router/                   # GoRouter (appRouterProvider + Auth Guard)
│   ├── theme/                    # AppTheme (Kantumruy Pro + Inter)
│   └── widgets/                  # AppShell (5-Tab Nav), SubPageAppBar, ProductCard
└── features/                     # មុខងារនីមួយៗដាច់ដោយឡែក
    ├── splash/
    ├── auth/
    ├── products/
    ├── wishlist/
    ├── cart/
    ├── checkout/
    ├── orders/
    ├── notifications/
    └── settings/
```

---

## 2. កិច្ចការសំខាន់ៗដែលបានអនុវត្ត (Key Tasks & Deliverables)

### 2.1 Configuration & Render Cold-Start Readiness (`lib/core/config/app_config.dart`)
- **Base URL Resolution**៖ អាន `--dart-define=API_BASE_URL` ជាមុន ហើយ Fallback ទៅ `http://10.0.2.2:5000/api` (Android Emulator), `http://127.0.0.1:5000/api` (Desktop/Web Debug), និង `https://localbrand-cambodia.onrender.com/api` (Release)។
- **Network Timeouts**៖ កំណត់ `connectTimeout = 60s` និង `receiveTimeout = 60s` ដើម្បីទ្រាំទ្រ Render Free Tier Cold Start។
- **Bakong Quota Protection**៖ កំណត់ `khqrPollInterval = 3s` ដើម្បីកុំឱ្យហៅ Poll ញឹកញាប់ពេក។

### 2.2 HTTP Client, Error Handling & Health Check (`lib/core/api/`)
- **`ApiClient` (`api_client.dart`)**៖
  - ភ្ជាប់ Dio Interceptor បន្ថែម `Authorization: Bearer <token>` ដោយស្វ័យប្រវត្តិពី `TokenStorage` (`FlutterSecureStorage`)។
  - ចាប់ Status `401 Unauthorized` ហើយបញ្ជូន Event តាម `SessionEvents` ដើម្បី Logout UI ដោយស្វ័យប្រវត្តិ។
- **`ApiException` (`api_exception.dart`)**៖ បំប្លែង DioError / Network Error ទៅជា Error Message ច្បាស់លាស់។
- **`HealthService` (`health_service.dart`)**៖ ហៅ `GET /api/health` ដើម្បីពិនិត្យស្ថានភាព Backend & MongoDB (`reachable`, `dbConnected`) ដោយមិន Throw Error ពេល Offline។

### 2.3 Bilingual Theme & Currency (`lib/core/theme/`, `lib/core/constants/`)
- **Typography**៖ ប្រើ `Kantumruy Pro` (សម្រាប់អក្សរខ្មែរ) និង `Inter` (សម្រាប់អក្សរអង់គ្លេស/លេខ) តាម `google_fonts`។
- **Theme**៖ គាំទ្រ **Light Mode** (`#F8FAFC` / `#FFFFFF` + Royal Blue `#2563EB`) និង **Dark Mode** (`#070D19` / `#0F172A`)។
- **Currency & Language**៖ ប្តូរភាសា `ខ្មែរ / EN` និងរូបិយប័ណ្ណ `USD ($) / KHR (៛)` (`1 USD = 4,100 ៛`) បានភ្លាមៗទូទាំងកម្មវិធី។

### 2.4 Routing & 5-Tab App Shell (`lib/core/router/app_router.dart`, `lib/core/widgets/app_shell.dart`)
- **`appRouterProvider`**៖ រក្សា Single `GoRouter` Instance ជាមួយ `refreshListenable` តាមដាន `authStateProvider` និង `authRestoringProvider`។
- **Auth Guard**៖ បញ្ជូនអ្នកប្រើមិនទាន់ Login ទៅ `/auth` ដោយស្វ័យប្រវត្តិ និងបញ្ជូនអ្នក Login រួចទៅ `/`។
- **`AppShell`**៖ បង្កើត 5-Tab Navigation Bar (`ទំព័រដើម`, `ទំនិញ`, `កន្ត្រកទំនិញ`, `បញ្ជីចង់បាន`, `ការកំណត់`) ដែលរក្សា Layout ស្អាតទាំងលើ Mobile និង Desktop Web។

---

## 3. ការផ្ទៀងផ្ទាត់ប្រចាំសប្តាហ៍ (Week 1 Verification)

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/api_foundation_test.dart` | HTTPS fallback, 60s timeout, 3s KHQR poll interval, debug local URL | ✅ PASS |
| `test/router_auth_guard_test.dart` | Single `GoRouter` instance & redirect ពេល login/logout/401 | ✅ PASS |
| `test/cambodia_data_test.dart` | ខេត្ត ២៥, ក្រុមហ៊ុនដឹកជញ្ជូន, និងការបម្លែង USD/KHR | ✅ PASS |

---

⬅️ ត្រឡប់ទៅ [[Home]] | បន្ទាប់៖ [[Week 2 — Auth, Splash & Profile|Week-2-Auth-Splash-Profile]] ➡️
