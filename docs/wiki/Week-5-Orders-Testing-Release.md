# Week 5 — Orders Tracking, 4-Concept Testing, Release APK & GitHub

**រយៈពេល**៖ សប្តាហ៍ទី ៥ (Day 29 – Day 35)  
**គោលដៅស្នូល (Weekly Objective)**៖ បញ្ចប់ប្រព័ន្ធគ្រប់គ្រង និងតាមដានការកុម្ម៉ង់ (`OrdersScreen`, `OrderDetailScreen`, `TrackOrderScreen`), កែលម្អគុណភាពកូដឱ្យស្អាតតាមស្តង់ដារ, ផ្ទៀងផ្ទាត់តេស្តទាំង **4 Testing Concepts** (`106/106` pass), Build Android Release APK, និងរៀបចំ GitHub Repository + Wiki + CI សម្រាប់ Demo ក្នុងថ្នាក់រៀន។

---

## 1. លំហូរការកុម្ម៉ង់ និងការត្រួតពិនិត្យគុណភាព (Order Lifecycle & CI Pipeline)

```mermaid
flowchart LR
    Order["Order Created (KHQR Paid / COD)"] --> Shipping["កំពុងដឹកជញ្ជូន (VET / J&T)"]
    Shipping -->|"តាមដានផ្ទាល់"| Detail["OrderDetailScreen (Timeline + Receipt)"]
    Shipping -->|"បានទទួលរួច"| Delivered["បានទទួល (Completed)"]
    Delivered -->|"វាយតម្លៃ ★"| Points["+50 BluePoints"]
    Delivered -->|"ទិញម្តងទៀត"| Reorder["Add Items back to Cart"]
```

```mermaid
flowchart LR
    Push["Git Push (main)"] --> Format["dart format --set-exit-if-changed"]
    Format --> Analyze["flutter analyze --no-pub (0 issues)"]
    Analyze --> Test["flutter test --no-pub (106/106 pass)"]
    Test --> APK["flutter build apk --release"]
```

---

## 2. រចនាសម្ព័ន្ធឯកសារក្នុង Week 5 (Module & Release Breakdown)

```text
flutter_app/
├── lib/features/orders/
│   ├── orders_screen.dart                 # Status filter pills, search, spotlight, confirm received, rate, reorder
│   ├── order_detail_screen.dart           # Vertical tracking timeline, copyable tracking code, itemized receipt
│   ├── track_order_screen.dart            # Search & track order by order/tracking number
│   ├── order_repository.dart              # Orders CRUD & status sync with backend
│   └── pending_payment_store.dart         # Track unpaid KHQR orders across sessions
├── .github/workflows/
│   └── flutter_ci.yml                     # Automated format, analyze, and test workflow on push/PR
├── README.md                              # Project overview, features, architecture, setup & build guide
├── PROJECT_PLAN.md                        # Standalone 5-week project plan
└── docs/wiki/                             # 8 GitHub Wiki pages (Home, Week 1–5, Test Plan, Test Results)
```

---

## 3. លម្អិតមុខងារសំខាន់ៗ (Detailed Specifications)

### 3.1 `OrdersScreen`, `OrderDetailScreen` & `TrackOrderScreen`
- **Status Pills & Search**៖ ចម្រោះតាម `ទាំងអស់`, `កំពុងដឹកជញ្ជូន`, `បានទទួល`, `បានបោះបង់` និងស្វែងរកតាមលេខកុម្ម៉ង់ ឬឈ្មោះទំនិញ។
- **Interactive Order Lifecycle**៖
  - ចុច `តាមដានផ្ទាល់` ឬកាតកុម្ម៉ង់ → បើក `OrderDetailScreen` បង្ហាញ Vertical Tracking Timeline, លេខកូដតាមដាន (`VET-884920KH`) អាចចម្លងបាន និងវិក្កយបត្រលម្អិត។
  - ចុច `បានទទួលរួច` (Confirm Received) លើការកុម្ម៉ង់កំពុងដឹកជញ្ជូន → ប្តូរស្ថានភាពទៅ `បានទទួល` ហើយបង្ហាញប៊ូតុង `វាយតម្លៃ ★` (+50 BluePoints) និង `ទិញម្តងទៀត`។
  - ការកុម្ម៉ង់ដែលមិនទាន់បង់ប្រាក់ KHQR អាចបន្តបង់ប្រាក់ ឬបោះបង់បាន។

### 3.2 Code Quality & Modular Refactoring
- បំបែក Screen ធំៗ (`home_screen.dart`, `shop_screen.dart`, `wishlist_screen.dart`, `security_screen.dart`, `address_form_screen.dart`, `order_detail_screen.dart`) ទៅជា `StatelessWidget` តូចៗដាច់ដោយឡែក។
- ប្រើ `const` Constructors, `flutter_lints` (`analysis_options.yaml`), និង `dart format` ឱ្យស្តង់ដារទូទាំង ១៤៧ ឯកសារ។

### 3.3 4-Concept Testing & GitHub Actions CI
- ដំណើរការតេស្តទាំង **26 files (106 test cases)** គ្របដណ្តប់៖
  1. **Unit Testing**
  2. **Widget Testing**
  3. **Integration & API Contract Testing**
  4. **Resilience, Cold-Start & Performance Testing**
- កំណត់ `.github/workflows/flutter_ci.yml` ដើម្បីឱ្យ GitHub រត់ `flutter pub get`, `dart format`, `flutter analyze`, និង `flutter test` រាល់ពេល Push។

### 3.4 Release APK & Class Demo Preparation
- Build Android APK (`flutter build apk --release`) ជាមួយ `com.example.localbrand`, Android OAuth `SHA-1`, `GOOGLE_CLIENT_ID`, និង Render HTTPS Backend។
- ត្រៀម `README.md`, `PROJECT_PLAN.md`, និងទំព័រ Wiki ទាំង ៨ សម្រាប់ការបង្ហាញក្នុងថ្នាក់រៀន។

---

## 4. ផែនការការងារប្រចាំថ្ងៃក្នុង Week 5 (Daily Schedule)

| ថ្ងៃ | កិច្ចការអនុវត្ត (Tasks) | លទ្ធផល (Output) |
| :--- | :--- | :--- |
| **Day 29** | អភិវឌ្ឍ `OrdersScreen` (Status pills, Spotlight, Confirm Received, Rate, Reorder) | Orders CRUD UI |
| **Day 30** | អភិវឌ្ឍ `OrderDetailScreen` & `TrackOrderScreen` (Vertical Timeline + Copy Tracking) | Full tracking experience |
| **Day 31** | Refactor Screen ធំៗជា Modular Widgets និងសម្អាត `flutter analyze` | 0 lint issues |
| **Day 32** | សរសេរ និងផ្ទៀងផ្ទាត់ 4-Concept Testing Suite ទាំង ២៦ Files (១០៦ ករណី) | 106/106 tests pass |
| **Day 33** | តេស្ត Mobile + Desktop Web Responsive Layout និងកែសម្រួល Bug ចុងក្រោយ | Zero overflow |
| **Day 34** | Build Android APK (`app-debug.apk` / `app-release.apk`) & តេស្ត Google Sign-In | APK ready for demo |
| **Day 35** | រៀបចំ GitHub Repo (`flutter_app` only), CI Workflow, `README.md`, `PROJECT_PLAN.md`, និង Wiki | Ready for presentation |

---

## 5. លក្ខណៈវិនិច្ឆ័យផ្ទៀងផ្ទាត់ Week 5 (Acceptance Criteria & Tests)

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/orders_test.dart` | Order model serialization & status transitions | ✅ PASS |
| `test/orders_redesign_test.dart` | `OrdersScreen` → `OrderDetailScreen` navigation & timeline | ✅ PASS |
| `test/track_order_screen_test.dart` | Order tracking search & timeline display | ✅ PASS |
| `test/widget_test.dart` | Mobile 5-tab layout, lang/theme toggle, & Desktop WebApp layout | ✅ PASS |

---

⬅️ មុន៖ [[Week 4 — Cart, Vouchers, Checkout & KHQR|Week-4-Cart-Vouchers-Checkout-KHQR]] | 🏠 [[Home]] | បន្ទាប់៖ [[Test Plan (4 Testing Concepts)|Test-Plan-4-Concepts]] ➡️
