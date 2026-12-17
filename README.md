# localbrand. — Khmer Streetwear & Lifestyle E-Commerce App (Flutter)

A bilingual (**ខ្មែរ / English**) Flutter e-commerce mobile & web application built for **localbrand.** Cambodia, featuring Render cold-start warmup, Google Sign-In, 4-level Cambodian address selection, VET & J&T Express shipping, and live **Bakong KHQR** payment verification.

---

## Key Features

- **Splash & Render Cold-Start Warmup**: Animated `localbrand.` splash screen that pings `/api/health` on Render, crawls smoothly during cold starts, supports auto-retry, and restores JWT sessions.
- **Authentication & Security**:
  - Email/Password Sign In & Registration with password strength indicator.
  - **Continue with Google** (auto-login & auto-register via Google OAuth 2.0 + JWT).
  - Security settings with 2FA (SMS/Telegram OTP & Authenticator), recovery codes, biometrics toggle, and active device sessions.
- **Product Discovery**:
  - **Home**: Swipeable multi-color lookbook carousel, color-coded categories, flash deals countdown, style mood pills, and quick-view size picker.
  - **Shop**: Search, sort, color swatch dots, price slider, Grid/List toggle, and instant wishlist hearting.
  - **Wishlist & Notifications**: Real-time order/promo/security alerts feed with unread counter and category filters.
- **Cart, Vouchers & Checkout**:
  - **Cart**: Free-shipping progress bar ($50 threshold), circular quantity steppers, promo codes, and cross-sell shelf.
  - **Vouchers**: Perforated coupon tickets, code redemption (`WELCOME10`, `LOCAL20`, VIP), and one-tap copy/use.
  - **Checkout & KHQR**: Offline 4-level Cambodia Gazetteer (Province → District → Commune → Village), VET Express / J&T Express selection, Bakong KHQR ticket card with live polling, and verified payment success sheet.
- **Orders & Profile Persistence**:
  - Order history, live delivery spotlight, vertical tracking timeline, rating (`+50 BluePoints`), and reorder.
  - Profile photo upload (camera/gallery/URL) synced to MongoDB (`PATCH /api/auth/me`) across logout and refresh.
  - Full Light/Dark theme and `ខ្មែរ` / `EN` language switching with USD (`$`) / KHR (`៛`) currency formatting.

---

## Architecture (Feature-First + Riverpod + GoRouter)

```text
lib/
├── main.dart                  # App entrypoint (showSplash: true)
├── app.dart                   # MaterialApp.router + Splash overlay
├── core/
│   ├── api/                   # Dio ApiClient, ApiException, HealthService
│   ├── auth/                  # AuthService (Email + Google + Profile), TokenStorage
│   ├── config/                # AppConfig (API_BASE_URL, GOOGLE_CLIENT_ID, timeouts)
│   ├── constants/             # Cambodia provinces, carriers, payment methods, currency
│   ├── providers/             # Global providers (theme, language, currency)
│   ├── router/                # GoRouter + AuthSessionNotifier guard
│   ├── theme/                 # AppTheme light/dark + GoogleFonts
│   └── widgets/               # AppShell (5-tab nav), reusable headers
└── features/
    ├── splash/                # SplashScreen + Render warmup
    ├── auth/                  # AuthScreen (Sign In / Create Account / Google)
    ├── products/              # HomeScreen, ShopScreen, CatalogRepository
    ├── wishlist/              # WishlistScreen
    ├── cart/                  # CartScreen, CartNotifier
    ├── checkout/              # CheckoutScreen, KhqrPaymentScreen, TicketCard
    ├── orders/                # OrdersScreen, OrderDetailScreen, TrackOrderScreen
    ├── notifications/         # NotificationsScreen
    └── settings/              # SettingsScreen, EditProfile, Addresses, Payments, Security, Vouchers
```

---

## Getting Started

### Prerequisites
- Flutter SDK (stable, Dart `^3.14.2`)
- Android Studio / Android SDK (for APK builds)

### Install & Run
```powershell
flutter pub get
flutter run
```

### Run with Custom Backend / Google Client ID
```powershell
flutter run `
  --dart-define=API_BASE_URL=https://localbrand-cambodia.onrender.com/api `
  --dart-define=GOOGLE_CLIENT_ID=939103237616-mhsneela1gk3ccgbf85qc2s515j5eeb3.apps.googleusercontent.com
```

### Build Release APK
```powershell
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`

---

## Testing & Verification
The project follows a **4-Concept Testing Strategy** across **26 test files (106 test cases)**:
```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
```

---

## Project Documentation (GitHub Wiki)
All planning and test documentation is located in [`docs/wiki/`](docs/wiki/Home.md):
- [Wiki Home](docs/wiki/Home.md)
- [Week 1 — Foundation & Architecture](docs/wiki/Week-1-Foundation-Architecture.md)
- [Week 2 — Auth, Splash & Profile](docs/wiki/Week-2-Auth-Splash-Profile.md)
- [Week 3 — Discovery (Home, Shop, Wishlist)](docs/wiki/Week-3-Discovery-Home-Shop-Wishlist.md)
- [Week 4 — Cart, Vouchers, Checkout & KHQR](docs/wiki/Week-4-Cart-Vouchers-Checkout-KHQR.md)
- [Week 5 — Orders, 4-Concept Testing & Release](docs/wiki/Week-5-Orders-Testing-Release.md)
- [Test Plan (4 Concepts)](docs/wiki/Test-Plan-4-Concepts.md)
- [Test Results](docs/wiki/Test-Results.md)
- [Interactive UAT Checklist & PDF Export](docs/uat/uat-checklist.html)
