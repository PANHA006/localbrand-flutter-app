# Week 5 — Orders Tracking, 4-Concept Testing, Release APK & GitHub

## គោលដៅប្រចាំសប្តាហ៍ (Weekly Goal)
បញ្ចប់ប្រព័ន្ធតាមដានការកុម្ម៉ង់ (`Orders` & `Track Order`), ពង្រឹងគុណភាពកូដតាមគោលការណ៍ **4 Testing Concepts**, Build Release APK សម្រាប់ Android, និងរៀបចំ GitHub Repository + Wiki សម្រាប់ Demo។

---

## កិច្ចការដែលបានអនុវត្ត (Deliverables)
1. **Orders & Live Tracking (`lib/features/orders/`)**:
   - `OrdersScreen`: ស្ថានភាព Filters (`ទាំងអស់`, `កំពុងដឹកជញ្ជូន`, `បានទទួល`, `បានបោះបង់`), ប៊ូតុងបញ្ជាក់ការទទួល (`បានទទួលរួច`), វាយតម្លៃ (`+50 BluePoints`) និង `ទិញម្តងទៀត`។
   - `OrderDetailScreen` & `TrackOrderScreen`: Vertical Tracking Timeline, Tracking Code (`VET-...`), និងវិក្កយបត្រលម្អិត។
2. **Code Quality & Refactoring**:
   - បំបែក Screen ធំៗជា Stateless Widget តូចៗ, ប្រើ `const` Constructors, ដោះស្រាយ Lint Warnings ទាំងអស់ (`flutter analyze --no-pub` → `No issues found!`)។
3. **4-Concept Testing Suite (`test/`)**:
   - រៀបចំ និងដំណើរការតេស្តទាំង **២៦ Files (១០៦ ករណី)** គ្របដណ្តប់ Unit, Widget, Integration/Contract, និង Resilience/Performance Testing។
4. **Release Build & GitHub Documentation**:
   - កំណត់ GitHub Actions CI (`.github/workflows/flutter_ci.yml`), `README.md`, និងទំព័រ GitHub Wiki ទាំង ៨ ទំព័រ។
   - Build Android APK (`flutter build apk --release`) ជាមួយ `GOOGLE_CLIENT_ID` និង Render HTTPS Endpoint រួចរាល់សម្រាប់ Demo ក្នុងថ្នាក់។

---

## ការផ្ទៀងផ្ទាត់ប្រចាំសប្តាហ៍
- `orders_test.dart`, `orders_redesign_test.dart`, `track_order_screen_test.dart`: តេស្តការគ្រប់គ្រង និងតាមដានការកុម្ម៉ង់។
- `widget_test.dart`: តេស្ត Mobile + Desktop WebApp Layout និងការប្តូរភាសា/Theme។
- សូមមើលលម្អិតក្នុង [[Test Plan (4 Testing Concepts)|Test-Plan-4-Concepts]] និង [[Test Results|Test-Results]]។
