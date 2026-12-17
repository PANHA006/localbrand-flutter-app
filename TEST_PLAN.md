# Test Plan — 4 Testing Concepts (`localbrand.` Flutter App)

> ឯកសារផែនការធ្វើតេស្តផ្លូវការសម្រាប់ `flutter_app` (សង្ខេប និងតារាង Mapping លម្អិតសូមមើលបន្ថែមក្នុង [docs/wiki/Test-Plan-4-Concepts.md](docs/wiki/Test-Plan-4-Concepts.md) និងលទ្ធផលជាក់ស្តែងក្នុង [docs/wiki/Test-Results.md](docs/wiki/Test-Results.md))។

## 1. គោលការណ៍តេស្តទាំង ៤ (4 Testing Concepts)

1. **Unit Testing (`6 files`)** — តេស្ត Business Logic, `AppConfig`, `AuthService`, `CartNotifier`, `OrderModel`, `CambodiaData`, និង `CustomerProfileNotifier`។
2. **Widget Testing (`11 files`)** — តេស្ត UI Screens, Form Validation, Theme/Language Toggle, Bottom Sheets (`KhqrSuccessSheet`, Size Picker, Photo Picker), និង Layout Overflow។
3. **Integration & API Contract Testing (`8 files`)** — តេស្ត `GoRouter` Auth Guard (`login/logout/401`), Checkout/Orders Flows, និង MongoDB JSON Schema Contract។
4. **Resilience, Cold-Start & Performance Testing (`5 cross-cutting files`)** — តេស្ត Render Cold-Start Warmup (`~5s` delay + 3 retries), `60s` Timeout, `3s` Bakong Quota, Offline 4-Level Cambodia Gazetteer, Scoped Persistence, និង Mobile/Desktop Responsive Layouts។

## 2. ការដំណើរការ និងលទ្ធផលផ្ទៀងផ្ទាត់ (Verification)

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
```

- **Code Formatting**: `Formatted 147 files (0 changed)` ✅
- **Static Analysis**: `No issues found!` ✅
- **Test Suite**: **106 / 106 tests passed** across **26 test files** ✅
