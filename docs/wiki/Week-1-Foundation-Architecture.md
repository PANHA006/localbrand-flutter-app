# Week 1 — Project Planning, Architecture & Core Foundation

## គោលដៅប្រចាំសប្តាហ៍ (Weekly Goal)
រៀបចំគ្រឹះស្ថាបត្យកម្មកូដ (Feature-First Architecture), ប្រព័ន្ធ Theme ពីរពណ៌ (Light/Dark), ការកំណត់ API Client, និងប្រព័ន្ធ Navigation (`GoRouter`) ឱ្យរឹងមាំមុនចាប់ផ្តើមសរសេរអេក្រង់នីមួយៗ។

---

## កិច្ចការដែលបានអនុវត្ត (Deliverables)
1. **Feature-First Folder Structure**:
   - `lib/core/` — ផ្ទុកកូដប្រើរួម (`api/`, `auth/`, `config/`, `constants/`, `providers/`, `router/`, `theme/`, `widgets/`)។
   - `lib/features/` — បំបែកតាមមុខងារ (`splash/`, `auth/`, `products/`, `wishlist/`, `cart/`, `checkout/`, `orders/`, `notifications/`, `settings/`)។
2. **Configuration & API Foundation (`lib/core/config/app_config.dart`, `lib/core/api/`)**:
   - កំណត់ `API_BASE_URL` តាម `--dart-define` ជាមួយ Hosted Fallback (`https://localbrand-cambodia.onrender.com/api`)។
   - កំណត់ `connectTimeout` & `receiveTimeout` ៦០ វិនាទី ដើម្បីទ្រាំទ្រ Render Cold Start និង `khqrPollInterval = 3s`។
   - បង្កើត `ApiClient` (Dio + JWT Bearer Interceptor + 401 `SessionEvents`) និង `HealthService` (`GET /api/health`)។
3. **Theme & Localization (`lib/core/theme/app_theme.dart`, `lib/core/providers/app_providers.dart`)**:
   - គាំទ្រ Light Mode / Dark Mode និងភាសា `ខ្មែរ` / `EN` ជាមួយ Font `Kantumruy Pro` + `Inter`។
   - គាំទ្ររូបិយប័ណ្ណ USD (`$`) និង KHR (`៛`)។
4. **Routing & App Shell (`lib/core/router/app_router.dart`, `lib/core/widgets/app_shell.dart`)**:
   - បង្កើត `appRouterProvider` ជាមួយ Auth Guard បញ្ជូនអ្នកមិនទាន់ Login ទៅ `/auth`។
   - បង្កើត 5-Tab Bottom Navigation Bar (`ទំព័រដើម`, `ទំនិញ`, `កន្ត្រកទំនិញ`, `បញ្ជីចង់បាន`, `ការកំណត់`)។

---

## ការផ្ទៀងផ្ទាត់ប្រចាំសប្តាហ៍
- `api_foundation_test.dart`: ផ្ទៀងផ្ទាត់ URL Resolution, Timeouts, និង KHQR Poll Interval។
- `router_auth_guard_test.dart`: ផ្ទៀងផ្ទាត់ Single `GoRouter` Instance និង Redirect ពេល Login/Logout/401។
