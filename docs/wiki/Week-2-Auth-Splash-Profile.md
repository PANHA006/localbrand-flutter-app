# Week 2 — Splash Screen, Authentication, Google OAuth & Profile Sync

**រយៈពេល**៖ សប្តាហ៍ទី ២ (Day 8 – Day 14)  
**គោលដៅស្នូល (Weekly Objective)**៖ បង្កើតលំហូរបើកកម្មវិធី (`SplashScreen`) ដែលដោះស្រាយបញ្ហា Render Cold Start, ប្រព័ន្ធចូលគណនី និងចុះឈ្មោះ (Email/Password + **Continue with Google**), ការរក្សាទុករូបភាពប្រវត្តិរូបចូល MongoDB អចិន្ត្រៃយ៍ (`PATCH /api/auth/me`), និងផ្ទាំងសុវត្ថិភាព (`SecurityScreen`)។

---

## 1. លំហូរដំណើរការស្នូល (Core Flows)

### 1.1 Render Cold-Start Warmup & Session Restore (`SplashScreen`)
```mermaid
flowchart TD
    Start["App Launch (showSplash: true)"] --> Health["GET /api/health (up to 3 retries)"]
    Health -->|"Crawling 10% -> 85%"| Wait{"Server Reachable?"}
    Wait -->|"Yes & min 1.6s"| Done["Progress 100% -> / or /auth"]
    Wait -->|"No after 3 tries"| Offline["Show Retry / Continue ->"]
    Offline -->|"Retry"| Health
    Offline -->|"Continue ->"| Done
```

### 1.2 Continue with Google (Auto-Login & Auto-Register)
```mermaid
sequenceDiagram
    participant User
    participant App as AuthScreen / AuthService
    participant Google as Google OAuth (Web/Android)
    participant API as Backend (/api/auth/google)
    participant DB as MongoDB (User)

    User->>App: Tap "Continue with Google"
    App->>Google: Request idToken (Mobile) or accessToken (Web)
    Google-->>App: Return verified Google Token
    App->>API: POST /api/auth/google
    API->>DB: Find by googleId/email or Auto-Create User
    DB-->>API: User document
    API-->>App: { token (JWT), user { id, email, name, avatarUrl } }
    App->>App: Save JWT to SecureStorage & navigate /
```

---

## 2. រចនាសម្ព័ន្ធឯកសារក្នុង Week 2 (Module Breakdown)

```text
lib/features/
├── splash/
│   ├── splash_screen.dart                 # Warmup state machine, timers, Render retry, auth restoring check
│   └── widgets/
│       ├── splash_brand_hero.dart         # Double-ring bag emblem + gold star, localbrand., feature pills
│       └── splash_loading_footer.dart     # Gradient progress bar, percentage, Skip/Retry, 256-bit SSL footer
├── auth/
│   ├── auth_screen.dart                   # Sign In / Create Account tabs, password meter, Continue with Google
│   └── widgets/
│       └── auth_buttons.dart              # AuthSocialButton (full-width Google button + google_g.png)
└── settings/
    ├── edit_profile_screen.dart           # Camera/Gallery/URL avatar picker (400x400, q75) + profile form
    ├── security_screen.dart               # 2FA (SMS/Telegram OTP, Authenticator), Recovery Codes, Active Devices
    └── controllers/
        └── settings_controllers.dart      # CustomerProfileNotifier (Local ScopedPersistence + MongoDB sync)
```

---

## 3. លម្អិតមុខងារសំខាន់ៗ (Detailed Specifications)

### 3.1 `SplashScreen` — Render Cold-Start Warmup (`lib/features/splash/`)
- **Clean Canvas**៖ គ្មាន Top Bar, ប្រើ Pastel Radial Glows ស្រាលៗ និងគាំទ្រ Light/Dark Mode។
- **Brand Hero (`SplashBrandHero`)**៖ រូបសញ្ញាកាបូបក្នុងរង្វង់ Gradient ខៀវ-ស្វាយ + ផ្កាយមាស (`★`), អក្សរម៉ាក `localbrand.`, ផ្លាក `Khmer Streetwear • ភ្នំពេញ`, ពាក្យស្លោក និង Feature Pills ៣ (`KHQR Instant`, `VET & J&T`, `Blue+ Rewards`)។
- **Loading Sequence (`SplashLoadingFooter`)**៖
  - កើនឡើងយឺតៗ (`0% → 85%`) ខណៈរង់ចាំ `healthServiceProvider.check()` (បង្ហាញសារ Cold Start បើលើស ៤ វិនាទី)។
  - ធានារយៈពេលបង្ហាញអប្បបរមា `minDisplayDuration = 1600ms` ទោះបី Server ឆ្លើយតបលឿនក៏ដោយ។
  - ព្យាយាមភ្ជាប់ឡើងវិញដោយស្វ័យប្រវត្តិ (៣ ដង) និងផ្តល់ប៊ូតុង `ព្យាយាមម្តងទៀត` (`Retry`) + `រំលង →` / `បន្តចូលកម្មវិធី →`។
  - ប្រើ `MaterialApp.router` តែមួយគត់ក្នុង `app.dart` (`builder:` overlay) ដើម្បីការពារ Error `Could not navigate to initial route: "/auth"` លើ Flutter Web។

### 3.2 Email & Google Authentication (`lib/features/auth/`, `lib/core/auth/`)
- **Email/Password**៖
  - `Sign In` និង `Create Account` ជាមួយ Password Strength Meter (`Weak`, `Fair`, `Good`, `Strong`, អប្បបរមា ៨ តួ)។
  - `Forgot Password?` Bottom Sheet។
- **Continue with Google (`AuthService.signInWithGoogle`)**៖
  - ប៊ូតុងពេញជួរ (`Continue with Google`) ប្រើរូបភាព [google_g.png](file:///d:/Desktop/localbrand/flutter_app/assets/images/icons/google_g.png) (ដក Apple / Meta "Coming Soon" ចេញសម្រាប់ Demo)។
  - គាំទ្រទាំង **Flutter Web** (`clientId` + `web/index.html` meta tag + `accessToken` fallback) និង **Android APK** (`serverClientId` + SHA-1 + `idToken`)។
  - ផ្ញើ Token ទៅ `POST /api/auth/google` ដើម្បី Auto-Register ឬ Login ហើយរក្សាទុក JWT ក្នុង `TokenStorage`។

### 3.3 Profile Image Persistence (`PATCH /api/auth/me`)
- **បញ្ហាដែលបានដោះស្រាយ**៖ មុននេះរូបភាព Avatar រក្សាទុកតែក្នុង `SharedPreferences` ធ្វើឱ្យបាត់ពេល Logout ឬ Refresh Browser។
- **ដំណោះស្រាយ**៖
  - `EditProfileScreen` បង្ហាប់រូបភាពពី Camera/Gallery (`400x400`, `imageQuality: 75`) ជា Base64 Data URI ឬ URL។
  - `CustomerProfileNotifier.save()` រក្សាទុកក្នុង `ScopedPersistence` ផង និងហៅ `AuthService.updateProfile()` (`PATCH /api/auth/me`) ដើម្បីរក្សាទុកក្នុង MongoDB ផង។
  - `CustomerProfileNotifier._load()` ទាញ `user.avatarUrl` ពី `BackendUser` មកបង្ហាញវិញដោយស្វ័យប្រវត្តិក្រោយ Logout/Refresh/Login។

### 3.4 Security & 2FA (`lib/features/settings/security_screen.dart`)
- Master 2FA Toggle, ការជ្រើសវិធីសាស្ត្រ (`SMS / Telegram OTP`, `Authenticator App`), OTP Verification Test Sheet, Backup Recovery Codes, Face ID / Biometric Toggle, និង Active Device Sessions។

---

## 4. ផែនការការងារប្រចាំថ្ងៃក្នុង Week 2 (Daily Schedule)

| ថ្ងៃ | កិច្ចការអនុវត្ត (Tasks) | លទ្ធផល (Output) |
| :--- | :--- | :--- |
| **Day 8** | រចនា `SplashScreen`, `SplashBrandHero`, `SplashLoadingFooter` និង Render Warmup Logic | Splash screen + Render retry |
| **Day 9** | សរសេរ `AuthScreen` (Sign In / Create Account tabs, Password Strength, Validation) | Email/Password auth UI |
| **Day 10** | ភ្ជាប់ `google_sign_in`, `AppConfig.googleServerClientId`, និង `POST /api/auth/google` | Google Login & Auto-Register |
| **Day 11** | កែសម្រួលប៊ូតុង `Continue with Google` ពេញជួរ + `google_g.png` និងជួសជុល Web `clientId` | Web & APK Google OAuth ready |
| **Day 12** | សរសេរ `EditProfileScreen`, `PATCH /api/auth/me`, និង `CustomerProfileNotifier` MongoDB Sync | Persistent Profile Avatar |
| **Day 13** | អភិវឌ្ឍ `SecurityScreen` (2FA, Recovery Codes, Biometrics, Sessions) | Security center UI |
| **Day 14** | សរសេរ និងដំណើរការតេស្តទាំង ៦ ឯកសារ + `flutter analyze` | Tests ជាប់ ១០០% |

---

## 5. លក្ខណៈវិនិច្ឆ័យផ្ទៀងផ្ទាត់ Week 2 (Acceptance Criteria & Tests)

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/splash_screen_test.dart` | Brand Hero, ការរង់ចាំ Render ~5s delay, និង Retry/Continue ពេល Offline | ✅ PASS |
| `test/auth_screen_test.dart` | Form validation, Error SnackBar, និងប៊ូតុង `Continue with Google` (គ្មាន Apple/Meta) | ✅ PASS |
| `test/auth_service_test.dart` | JWT token storage, sign-in, និង session restore | ✅ PASS |
| `test/profile_avatar_persistence_test.dart` | Sync Avatar ទៅ Backend ពេល Save និងស្តារឡើងវិញក្រោយ Logout/Refresh | ✅ PASS |
| `test/edit_profile_avatar_test.dart` | Photo picker bottom sheet, URL input, និងលុបរូបភាព | ✅ PASS |
| `test/security_screen_test.dart` | 72px header, 2FA, password, sessions, និង delete account card | ✅ PASS |

---

⬅️ មុន៖ [[Week 1 — Foundation & Architecture|Week-1-Foundation-Architecture]] | 🏠 [[Home]] | បន្ទាប់៖ [[Week 3 — Discovery (Home, Shop, Wishlist)|Week-3-Discovery-Home-Shop-Wishlist]] ➡️
