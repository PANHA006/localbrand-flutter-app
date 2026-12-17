# Week 1 — Project Planning, Architecture & Core Foundation

**រយៈពេល**៖ សប្តាហ៍ទី ១ (Day 1 – Day 7)  
**គោលដៅស្នូល (Weekly Objective)**៖ កសាងគ្រឹះស្ថាបត្យកម្មកូដតាមស្តង់ដារ **Feature-First + Riverpod + GoRouter**, រៀបចំប្រព័ន្ធបណ្តាញ (`ApiClient` + JWT + Render Cold-Start Timeouts), ប្រព័ន្ធ Theme & ភាសា (`ខ្មែរ / EN`), និង Route Guard ដើម្បីឱ្យការអភិវឌ្ឍមុខងារក្នុងសប្តាហ៍ទី ២–៥ ដំណើរការបានលឿន គ្មានកូដស្ទួន និងងាយស្រួលធ្វើតេស្ត។

---

## 1. លំហូរស្ថាបត្យកម្ម (Layered Architecture)

កម្មវិធីត្រូវបានបែងចែកជា ៣ ស្រទាប់ដាច់ពីគ្នា ដើម្បីកុំឱ្យ Logic អាជីវកម្ម និងការហៅ API លាយឡំជាមួយ UI Widget៖

```mermaid
flowchart LR
    UI["UI Layer (Screens & Widgets)"] --> State["State Layer (Riverpod Notifiers)"]
    State --> Service["Service / Repository Layer"]
    Service --> Storage["Local Storage (SharedPreferences / SecureStorage)"]
    Service --> API["ApiClient (Dio + JWT Interceptor)"]
    API --> Backend["Express + MongoDB Backend (Render / Local)"]
```

- **UI Layer (`lib/features/*/screens & widgets`)**៖ បង្ហាញរូបរាង UI, ទទួល Action ពីអ្នកប្រើ និង Watch State ពី Riverpod។
- **State Layer (`Notifier / AsyncNotifier / Provider`)**៖ គ្រប់គ្រង State, Business Logic, និង Error/Loading States។
- **Service / Repository Layer (`lib/core/api`, `lib/core/auth`, `data/`)**៖ ទំនាក់ទំនងជាមួយ Express REST API និង Local Persistence។

---

## 2. រចនាសម្ព័ន្ធ Folder (Feature-First Structure)

```text
lib/
├── main.dart                     # Entrypoint: WidgetsFlutterBinding + ProviderScope + LocalbrandApp(showSplash: true)
├── app.dart                      # Single MaterialApp.router + Light/Dark Theme + Splash overlay builder
├── core/                         # កូដប្រើរួមទូទាំងកម្មវិធី
│   ├── api/
│   │   ├── api_client.dart       # Dio instance, JWT Bearer interceptor, 401 handler, error mapper
│   │   ├── api_exception.dart    # Structured ApiException (message, statusCode, isUnauthorized, isNetworkError)
│   │   └── health_service.dart   # GET /api/health (ApiHealth: reachable, dbConnected)
│   ├── auth/
│   │   ├── auth_service.dart     # AuthService & AuthSessionNotifier (restore, signIn, register, google, logout)
│   │   ├── session_events.dart   # Singleton event bus សម្រាប់ 401 Unauthorized auto-logout
│   │   ├── token_storage.dart    # FlutterSecureStorage (access token + cached user profile)
│   │   └── user_scope.dart       # Scoped persistence key helper តាម userId / email
│   ├── config/
│   │   └── app_config.dart       # Environment flags (--dart-define), URL resolution, timeouts
│   ├── constants/
│   │   ├── cambodia_data.dart    # 25 ខេត្ត/ក្រុង, ShippingCarrier (VET/J&T), PaymentMethod, formatPrice
│   │   └── promo_config.dart     # Free-shipping threshold ($50) & promo codes
│   ├── controllers/
│   │   ├── locale_controller.dart # ភាសាខ្មែរ ('km') / អង់គ្លេស ('en')
│   │   └── theme_controller.dart  # ThemeMode (Light / Dark)
│   ├── l10n/
│   │   └── app_strings.dart      # Bilingual UI dictionary
│   ├── providers/
│   │   └── app_providers.dart    # Global providers export
│   ├── router/
│   │   └── app_router.dart       # GoRouter instance, Auth Guard, និង route definitions ទាំងអស់
│   ├── theme/
│   │   └── app_theme.dart        # Material 3 Light & Dark themes + Kantumruy Pro / Inter
│   └── widgets/
│       ├── app_shell.dart        # 5-Tab Bottom Navigation Bar + Responsive Web/Mobile shell
│       ├── sub_page_app_bar.dart # Standard 72px header សម្រាប់ sub-pages
│       ├── product_card.dart     # Shared product card widget
│       └── home_header_widgets.dart # Branded header, notification bell, profile avatar
└── features/                     # មុខងារអាជីវកម្មនីមួយៗ (Week 2 – Week 5)
```

---

## 3. លម្អិតសមាសធាតុស្នូលក្នុង Week 1 (Core Modules)

### 3.1 `AppConfig` — ការកំណត់ Environment & Render Timeouts
ឯកសារ៖ `lib/core/config/app_config.dart`

| ការកំណត់ (Config) | តម្លៃ / លក្ខខណ្ឌ | មូលហេតុបច្ចេកទេស |
| :--- | :--- | :--- |
| **`API_BASE_URL` (Env)** | `--dart-define=API_BASE_URL=...` | អាចប្តូរ Server ពេល Build ដោយមិនប៉ះកូដ |
| **Android Debug Fallback** | `http://10.0.2.2:5000/api` | Android Emulator តភ្ជាប់មក Localhost ម៉ាស៊ីន Host |
| **Desktop / Web Debug** | `http://127.0.0.1:5000/api` | Flutter Web & Windows Debug តភ្ជាប់ Local Backend |
| **Release Fallback** | `https://localbrand-cambodia.onrender.com/api` | Production HTTPS Server នៅលើ Render |
| **`connectTimeout`** | `Duration(seconds: 60)` | ទ្រាំទ្រ Render Free Tier Cold Start (៣០–៦០ វិនាទី) |
| **`receiveTimeout`** | `Duration(seconds: 60)` | ការពារ Timeout ពេល Server កំពុងភ្ជាប់ MongoDB |
| **`khqrPollInterval`** | `Duration(seconds: 3)` | ការពារកុំឱ្យលើស Bakong Daily API Quota |

### 3.2 `ApiClient` & `SessionEvents` — សុវត្ថិភាព Token និង 401 Auto-Logout
ឯកសារ៖ `lib/core/api/api_client.dart`, `lib/core/auth/session_events.dart`
1. **Request Interceptor**៖ មុនផ្ញើរាល់ Request ទៅ Backend, `ApiClient` អាន JWT Token ពី `TokenStorage` (`FlutterSecureStorage`) រួចដាក់ `Authorization: Bearer <token>` ដោយស្វ័យប្រវត្តិ។
2. **Response / Error Interceptor**៖
   - ប្រសិនបើ Server ត្រឡប់ `401 Unauthorized` (Token ផុតកំណត់ ឬមិនត្រឹមត្រូវ) → លុប Token ក្នុង `TokenStorage` ហើយហៅ `SessionEvents.instance.notifyUnauthorized()`។
   - `AuthSessionNotifier` ទទួល Event ភ្លាម → កំណត់ `state = null` → `GoRouter` បញ្ជូនអ្នកប្រើទៅ `/auth` ដោយស្វ័យប្រវត្តិ។
3. **`HealthService`** (`lib/core/api/health_service.dart`)៖ ហៅ `GET /api/health` ដើម្បីត្រួតពិនិត្យ `reachable` និង `dbConnected` ដោយត្រឡប់ `ApiHealth.unreachable()` (មិន Throw Exception) ពេលគ្មានអ៊ីនធឺណិត។

### 3.3 Design System, Typography & Localization
ឯកសារ៖ `lib/core/theme/app_theme.dart`, `lib/core/constants/cambodia_data.dart`
- **Brand Color Palette**:
  - Primary Royal Blue: `#2563EB` / `#1D4ED8`
  - Accent Amber: `#F59E0B`
  - Light Surface: `#F8FAFC` / `#FFFFFF`
  - Dark Surface: `#070D19` / `#0F172A`
- **Typography**: ប្រើ `GoogleFonts.kantumruyProTextTheme()` រួមជាមួយ `Inter` ដើម្បីឱ្យអក្សរខ្មែរ និងលេខអង់គ្លេសអានច្បាស់ស្មើគ្នា។
- **Currency & Locale**: គាំទ្រ `ខ្មែរ (km)` / `English (en)` និងបម្លែងតម្លៃ `USD ($)` ↔ `KHR (៛)` (`4,100 ៛ / $1`) តាម `formatPrice(...)`។

### 3.4 `GoRouter` & 5-Tab `AppShell`
ឯកសារ៖ `lib/core/router/app_router.dart`, `lib/core/widgets/app_shell.dart`
- **Single `GoRouter` Instance (`appRouterProvider`)**៖ ប្រើ `_RouterRefreshNotifier` ស្តាប់ `authStateProvider` និង `authRestoringProvider` ដើម្បីធ្វើ Redirect ដោយមិនបង្កើត `GoRouter` ថ្មីឡើងវិញ (រក្សា Navigation Stack មិនឱ្យ Reset)។
- **តារាង Routes សំខាន់ៗ**៖

| Route Path | អេក្រង់ (Screen) | ប្រភេទ Layout | ការការពារ (Auth Guard) |
| :--- | :--- | :--- | :--- |
| `/splash` | `SplashScreen` | Full-screen | Public (អនុញ្ញាតជានិច្ច) |
| `/auth` | `AuthScreen` | Full-screen | Public (បើ Login រួច → Redirect `/`) |
| `/` | `HomeScreen` | `AppShell` (Tab 1) | Protected (ត្រូវ Login) |
| `/shop` | `ShopScreen` | `AppShell` (Tab 2) | Protected |
| `/cart` | `CartScreen` | `AppShell` (Tab 3) | Protected |
| `/wishlist` | `WishlistScreen` | `AppShell` (Tab 4) | Protected |
| `/settings` | `SettingsScreen` | `AppShell` (Tab 5) | Protected |
| `/checkout`, `/payment` | `CheckoutScreen`, `KhqrPaymentScreen` | Full-screen | Protected |
| `/orders`, `/track` | `OrdersScreen`, `TrackOrderScreen` | `AppShell` / Sub-page | Protected |

---

## 4. ផែនការការងារប្រចាំថ្ងៃក្នុង Week 1 (Daily Schedule)

| ថ្ងៃ | កិច្ចការអនុវត្ត (Tasks) | លទ្ធផល (Output) |
| :--- | :--- | :--- |
| **Day 1** | បង្កើត Flutter project, កំណត់ dependencies (`riverpod`, `go_router`, `dio`, `google_fonts`, `flutter_secure_storage`) | `pubspec.yaml`, Feature-first folders |
| **Day 2** | សរសេរ `AppConfig`, `ApiException`, `ApiClient`, និង `HealthService` | API layer រួចរាល់ |
| **Day 3** | សរសេរ `TokenStorage`, `SessionEvents`, `AuthService` (skeleton & restoreSession) | Secure token lifecycle |
| **Day 4** | រចនា `AppTheme` (Light/Dark), `LocaleController`, `ThemeController`, និង `cambodia_data.dart` | Theme & Bilingual foundation |
| **Day 5** | សរសេរ `appRouterProvider`, Auth Guard, និង 5-Tab `AppShell` (Mobile + Desktop responsive) | Navigation ពេញលេញ |
| **Day 6** | សរសេរ Unit & Integration Tests (`api_foundation_test.dart`, `router_auth_guard_test.dart`, `cambodia_data_test.dart`) | Tests ជាប់ ១០០% |
| **Day 7** | Run `dart format`, `flutter analyze`, និង Code Review មុនចូល Week 2 | 0 lint issues |

---

## 5. លក្ខណៈវិនិច្ឆ័យផ្ទៀងផ្ទាត់ Week 1 (Acceptance Criteria & Tests)
- ✅ `AppConfig.resolveApiBaseUrl` ជ្រើសរើស URL ត្រឹមត្រូវទាំង Debug (Emulator/Desktop) និង Release (HTTPS Render)។
- ✅ `AppConfig.connectTimeout` និង `receiveTimeout` ស្មើ `60s` និង `khqrPollInterval` ស្មើ `3s`។
- ✅ `appRouterProvider` រក្សា Single `GoRouter` Instance និង Redirect ត្រឹមត្រូវពេល Login, Logout, និង 401 Unauthorized។
- ✅ `flutter analyze --no-pub` ត្រឡប់ `No issues found!`។

---

⬅️ ត្រឡប់ទៅ [[Home]] | បន្ទាប់៖ [[Week 2 — Auth, Splash & Profile|Week-2-Auth-Splash-Profile]] ➡️
