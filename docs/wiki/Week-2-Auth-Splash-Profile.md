# Week 2 — Splash Screen, Authentication & User Profile Sync

## គោលដៅប្រចាំសប្តាហ៍ (Weekly Goal)
បង្កើតបទពិសោធន៍ចាប់ផ្តើមកម្មវិធី (`SplashScreen`) ដែលរង់ចាំ Render Backend Cold Start, ប្រព័ន្ធចូលគណនី/ចុះឈ្មោះ (Email + **Continue with Google**), និងការរក្សាទុកព័ត៌មាន និងរូបភាពប្រវត្តិរូបចូល MongoDB។

---

## កិច្ចការដែលបានអនុវត្ត (Deliverables)
1. **Splash Screen & Render Warmup (`lib/features/splash/`)**:
   - `SplashScreen`, `SplashBrandHero`, `SplashLoadingFooter`។
   - ហៅ `GET /api/health` ជាមួយ Auto-Retry (3 ដង), Smooth Progress Crawling ពេល Render Cold Start, ប៊ូតុង `រំលង →` / `ព្យាយាមម្តងទៀត`, និង `minDisplayDuration = 1600ms`។
2. **Email & Google Sign-In (`lib/features/auth/`, `lib/core/auth/`)**:
   - `AuthScreen` គាំទ្រទាំង **Sign In** និង **Create Account** ជាមួយ Password Strength Meter។
   - ប៊ូតុង **`Continue with Google`** ពេញជួរជាមួយ `assets/images/icons/google_g.png` គាំទ្រទាំង Mobile APK (`serverClientId`) និង Web (`clientId`)។
   - Backend `POST /api/auth/google` ផ្ទៀងផ្ទាត់ Token ពី Google និង Auto-Register ឬ Login ដោយស្វ័យប្រវត្តិ។
   - រក្សាទុក JWT ក្នុង `FlutterSecureStorage` (`TokenStorage`)។
3. **Profile & Security (`lib/features/settings/`)**:
   - `EditProfileScreen`: បញ្ចូលរូបភាពប្រវត្តិរូបពី Camera/Gallery/URL (បង្ហាប់ 400x400) និង Sync ទៅ MongoDB តាម `PATCH /api/auth/me` ដើម្បីរក្សាទុកអចិន្ត្រៃយ៍ទោះ Logout ឬ Refresh។
   - `SecurityScreen`: គ្រប់គ្រង 2FA, Change Password, Biometrics និង Active Sessions។

---

## ការផ្ទៀងផ្ទាត់ប្រចាំសប្តាហ៍
- `splash_screen_test.dart`: តេស្ត Brand Hero, Render Cold-Start Delay, និង Offline Retry/Continue។
- `auth_screen_test.dart` & `auth_service_test.dart`: តេស្ត Validation, Login Error, និង Google Sign-In flow។
- `profile_avatar_persistence_test.dart` & `security_screen_test.dart`: តេស្ត Avatar Sync និង Security UI។
