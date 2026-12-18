# localbrand. — Khmer Streetwear & Lifestyle E-Commerce App (Flutter)

![Flutter](https://img.shields.io/badge/Flutter-Stable-02569B?logo=flutter)
![Tests](https://img.shields.io/badge/Tests-106%20Passed-16A34A)
![Analyze](https://img.shields.io/badge/Analyze-0%20Issues-2563EB)
![Theme](https://img.shields.io/badge/Theme-Light%20%26%20Dark%20(20%2F20)-7C3AED)
![i18n](https://img.shields.io/badge/Language-%E1%9E%81%E1%9F%92%E1%9E%98%E1%9F%82%E1%9E%9A%20%2F%20English%20(20%2F20)-F59E0B)

A full-featured, bilingual (**ខ្មែរ / English**) Flutter e-commerce mobile & web application built for **localbrand.** Cambodia, featuring Render cold-start warmup, Google OAuth Sign-In, MongoDB profile avatar sync, 4-level offline Cambodian address selection, VET & J&T Express shipping, and live **Bakong KHQR** payment verification.

---

## Key Features

- **Splash & Render Cold-Start Warmup**: Animated `localbrand.` splash screen that pings `GET /api/health` on Render, crawls smoothly during cold starts, supports auto-retry & skip, and restores JWT sessions.
- **Authentication & Security**:
  - Bilingual Email/Password Sign In & Registration with password strength meter and quick `ខ្មែរ / EN` toggle.
  - Full-width **Continue with Google** button (`google_g.png`) supporting auto-login & auto-register via Google OAuth 2.0 + JWT on both Android APK and Flutter Web.
  - Security settings with 2FA (SMS/Telegram OTP & Authenticator), recovery codes, biometrics toggle, and active device sessions.
- **Product Discovery**:
  - **Home**: Swipeable multi-color lookbook carousel, color-coded categories, flash deals countdown, style mood pills, and quick-view size picker.
  - **Shop**: Search, sort, color swatch dots, price slider, Grid/List toggle, and instant wishlist hearting.
  - **Wishlist & Notifications**: Scoped per-user favorites and real-time order/promo/security alerts feed with unread counter and category filters.
- **Cart, Vouchers & Checkout**:
  - **Cart**: Free-shipping progress bar ($50 threshold), circular quantity steppers, promo codes, and cross-sell shelf.
  - **Vouchers**: Perforated coupon tickets, code redemption (`WELCOME10`, `LOCAL20`, VIP), and one-tap copy/use.
  - **Checkout, KHQR & E-Receipt**: Offline + Smart-Cached 4-level Cambodia Gazetteer (Province → District → Commune → Village), VET Express / J&T Express selection, Bakong KHQR ticket card with 3s live polling, branded bank app logos (`ABA`, `ACLEDA`, `Wing`, `Bakong`), full-screen `PaymentSuccessScreen` (`/payment-success`) with PNG E-Receipt capture, and automated Gmail SMTP E-Receipt delivery.
- **Orders, Theme & Profile Persistence**:
  - Order history, live delivery spotlight, vertical tracking timeline, rating (`+50 BluePoints`), and reorder.
  - Dedicated MongoDB `/api/addresses` persistence synced across logout and refresh, plus Profile photo upload (camera/gallery/URL) synced to MongoDB (`PATCH /api/auth/me`).
  - **100% Light & Dark Mode** and **100% Bilingual (`ខ្មែរ / English`)** across all 20 screens with USD (`$`) / KHR (`៛`) currency formatting.

---

## Architecture (Feature-First + Riverpod + GoRouter)

```text
lib/
├── main.dart                  # App entrypoint (showSplash: true)
├── app.dart                   # Single MaterialApp.router + Theme + Splash overlay builder
├── core/
│   ├── api/                   # Dio ApiClient, ApiException, HealthService
│   ├── auth/                  # AuthService (Email + Google + Profile), TokenStorage, SessionEvents
│   ├── config/                # AppConfig (API_BASE_URL, GOOGLE_CLIENT_ID, 60s timeouts)
│   ├── constants/             # Cambodia provinces, carriers, payment methods, currency
│   ├── providers/             # Global providers (theme, language, currency)
│   ├── router/                # GoRouter + AuthSessionNotifier guard
│   ├── theme/                 # AppTheme light/dark + Kantumruy Pro / Plus Jakarta Sans
│   └── widgets/               # AppShell (5-tab nav), SubPageAppBar, reusable headers & cards
└── features/
    ├── splash/                # SplashScreen + Render warmup
    ├── auth/                  # AuthScreen (Sign In / Create Account / Continue with Google)
    ├── products/              # HomeScreen, ShopScreen, CatalogRepository
    ├── wishlist/              # WishlistScreen + Scoped Persistence
    ├── cart/                  # CartScreen, CartNotifier
    ├── checkout/              # CheckoutScreen, KhqrPaymentScreen, PaymentSuccessScreen, KhqrTicketCard
    ├── orders/                # OrdersScreen, OrderDetailScreen, TrackOrderScreen
    ├── notifications/         # NotificationsScreen
    └── settings/              # SettingsScreen, EditProfile, Addresses, Payments, Security, Vouchers
```

---

## Getting Started

### Prerequisites
- Flutter SDK (stable, Dart `^3.14.2`)
- Android Studio / Android SDK (for Android APK builds)

### Install & Run
```powershell
flutter pub get
flutter run
```

### Run on Flutter Web (Fixed Port for Google OAuth)
```powershell
flutter run -d chrome --web-port=5050
```

### Run with Custom Backend / Google Client ID
```powershell
flutter run `
  --dart-define=API_BASE_URL=https://localbrand-cambodia.onrender.com/api `
  --dart-define=GOOGLE_CLIENT_ID=939103237616-mhsneela1gk3ccgbf85qc2s515j5eeb3.apps.googleusercontent.com
```

### Build Release APK (Windows PowerShell)
```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

---

## Testing & Verification (4 Testing Concepts)
The project is verified across **4 Testing Concepts** (**1. Unit**, **2. Integration**, **3. System**, **4. User Acceptance Testing (UAT)**) covering **26 test files (106 test cases)**:

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
```

- **Automated Results**: `147 files formatted`, `No issues found!`, `106 / 106 tests passed` — see [`TEST_RESULTS.md`](TEST_RESULTS.md).
- **UAT Checklist & PDF Export**: Open [`docs/uat/uat-checklist.html`](docs/uat/uat-checklist.html) in any browser to test all 16 UAT cases and export an A4 PDF report.

---

## Project Plan & Documentation (GitHub Wiki)
- [5-Week Project Plan (`PROJECT_PLAN.md`)](PROJECT_PLAN.md)
- [Test Results Report (`TEST_RESULTS.md`)](TEST_RESULTS.md)
- [Wiki Home](docs/wiki/Home.md)
- [Week 1 — Foundation & Architecture](docs/wiki/Week-1-Foundation-Architecture.md)
- [Week 2 — Auth, Splash & Profile](docs/wiki/Week-2-Auth-Splash-Profile.md)
- [Week 3 — Discovery (Home, Shop, Wishlist)](docs/wiki/Week-3-Discovery-Home-Shop-Wishlist.md)
- [Week 4 — Cart, Vouchers, Checkout & KHQR](docs/wiki/Week-4-Cart-Vouchers-Checkout-KHQR.md)
- [Week 5 — Orders, 4-Concept Testing & Release](docs/wiki/Week-5-Orders-Testing-Release.md)
- [Test Plan (4 Concepts)](docs/wiki/Test-Plan-4-Concepts.md)
- [Test Results (Wiki)](docs/wiki/Test-Results.md)
- [Interactive UAT Checklist & PDF Export](docs/uat/uat-checklist.html)
