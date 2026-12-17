# Week 3 — Product Discovery (Home, Shop, Wishlist & Notifications)

**រយៈពេល**៖ សប្តាហ៍ទី ៣ (Day 15 – Day 21)  
**គោលដៅស្នូល (Weekly Objective)**៖ បង្កើតបទពិសោធន៍រកមើលទំនិញ (`HomeScreen`, `ShopScreen`), ការរក្សាទុកទំនិញដែលចូលចិត្ត (`WishlistScreen`), និងប្រព័ន្ធជូនដំណឹងពិតប្រាកដ (`NotificationsScreen`) ដោយភ្ជាប់ទិន្នន័យទំនិញពី MongoDB Catalog និងគាំទ្រភាសាខ្មែរ/អង់គ្លេស។

---

## 1. លំហូរទិន្នន័យទំនិញ និងការជូនដំណឹង (Catalog & Alerts Flow)

```mermaid
flowchart LR
    API["GET /api/products (MongoDB)"] --> Repo["ProductRepository (catalogProvider)"]
    Repo -->|"Success / Offline Cache"| Home["HomeScreen (Carousel + Flash Deals)"]
    Repo --> Shop["ShopScreen (Search + Filter + Grid/List)"]
    Home & Shop -->|"Heart Tap"| Wish["WishlistController (Scoped Persistence)"]
    Home & Shop -->|"Quick View / Size"| Cart["CartNotifier"]
    Orders["Orders & Promos"] --> Notif["NotificationsScreen (Unread Badge + Feed)"]
```

---

## 2. រចនាសម្ព័ន្ធឯកសារក្នុង Week 3 (Module Breakdown)

```text
lib/features/
├── products/
│   ├── home_screen.dart                   # Hero carousel, categories, flash deals, mood pills, quick view
│   ├── shop_screen.dart                   # Search, sort, color swatches, price filter, Grid/List view
│   ├── product_repository.dart            # Fetch catalog from /api/products + MongoDB contract parsing
│   └── widgets/                           # HomePromoBanner, ShopFilterSheet, ShopColorFilterBar, ShopListCard
├── wishlist/
│   ├── wishlist_screen.dart               # Saved favorites list + quick add to cart
│   ├── controllers/
│   │   └── wishlist_controller.dart       # Scoped persistence per user (userId/email)
│   └── widgets/                           # WishlistCards, WishlistEmptyView, WishlistSections
└── notifications/
    └── notifications_screen.dart          # 72px header, category filter tabs, real+system alert feed, Mark all read
```

---

## 3. លម្អិតមុខងារសំខាន់ៗ (Detailed Specifications)

### 3.1 `HomeScreen` — បទពិសោធន៍ទំព័រដើម
- **Branded Header (`HomeHeaderWidgets`)**៖ រូបសញ្ញា `localbrand.`, ទីតាំង `Khmer Streetwear • ភ្នំពេញ`, ប៊ូតុងកណ្តឹងជូនដំណឹង (មាន Unread Badge), និងរូបភាពប្រវត្តិរូបអ្នកប្រើ។
- **Swipeable Multi-Color Hero Carousel**៖ Lookbook ៣ ផ្ទាំង (Cobalt/Violet Streetwear Tees, Coral-Orange Sneaker Fest, Emerald Accessories + `WELCOME10`)។
- **Color-Coded Category Cards & Style Mood Pills**៖
  - Categories: `ទាំងអស់`, `សម្លៀកបំពាក់`, `ស្បែកជើង`, `គ្រឿងតុបតែង`។
  - Mood Pills: `ក្រោម $15`, `ម៉ូដថ្មី`, `បញ្ចុះតម្លៃ`។
- **Flash Deals (`បញ្ចុះតម្លៃពិសេស`) & Quick View**៖ បង្ហាញ Stock Progress Bar និងបើក Size Picker Bottom Sheet (`S`, `M`, `L`, `XL`) ពេលចុចលើទំនិញ។

### 3.2 `ShopScreen` — ការស្វែងរក និងចម្រោះទំនិញ
- **Search & Controls**៖ Live Search Bar + ប៊ូតុង **Sort (`ពេញនិយម`)** + ប៊ូតុង **Filter (`ចម្រោះ`)** + **Grid / List View Toggle**។
- **Lookbook Strip & Color Swatches**៖ ប៉ះចំណុចពណ៌ (`Black`, `White`, `Blue`, `Purple`, `Gray`) ដើម្បីចម្រោះទំនិញភ្លាមៗ ឬបើក Filter Bottom Sheet ដើម្បីអូស Max Price Slider។
- **Clean Card & Red Heart**៖ កាតបែប List (`ShopListCard`) ស្អាតដូច Cart Card និងប៊ូតុងបេះដូងពណ៌ក្រហម (`Colors.red`) ពេលដាក់ចូល Wishlist។

### 3.3 `WishlistScreen` & `NotificationsScreen`
- **`WishlistScreen`**៖ រក្សាទុកទំនិញដែលចូលចិត្តតាមគណនី User (`ScopedPersistence`), បង្ហាញ Empty State ស្អាត (គ្មាន Background ក្រាស់ជុំវិញ) និងអនុញ្ញាតឱ្យបន្ថែមចូល Cart ផ្ទាល់។
- **`NotificationsScreen`**៖
  - ក្បាលទំព័រ `72px` ស្តង់ដារជាមួយប៊ូតុង `អានទាំងអស់` និងប៊ូតុង Preferences Gear។
  - Filter Tabs (`ទាំងអស់`, `មិនទាន់អាន`, `ការកុម្ម៉ង់ & ដឹកជញ្ជូន`, `ប្រូម៉ូសិន & គូប៉ុង`, `សុវត្ថិភាព & ពិន្ទុ`)។
  - បញ្ចូល Real Notifications (ការកុម្ម៉ង់ថ្មី, ការបង់ប្រាក់ KHQR, ពិន្ទុ) រួមជាមួយ Promo Alerts (`LOCAL20`)។

---

## 4. ផែនការការងារប្រចាំថ្ងៃក្នុង Week 3 (Daily Schedule)

| ថ្ងៃ | កិច្ចការអនុវត្ត (Tasks) | លទ្ធផល (Output) |
| :--- | :--- | :--- |
| **Day 15** | សរសេរ `ProductRepository` & `catalogProvider` (`GET /api/products` + JSON Contract) | Catalog stream + MongoDB parsing |
| **Day 16** | អភិវឌ្ឍ `HomeScreen` (Branded Header, Hero Carousel, Category Cards, Mood Pills) | Home discovery UI |
| **Day 17** | បន្ថែម Flash Deals Shelf, Stock Bars និង Quick-View Size Picker Sheet | Interactive Home quick-add |
| **Day 18** | អភិវឌ្ឍ `ShopScreen` (Search, Sort, Color Swatches, Price Slider, Grid/List Toggle) | Full catalog filter experience |
| **Day 19** | អភិវឌ្ឍ `WishlistScreen` + `WishlistController` (Red Heart + Scoped Persistence) | Persistent Wishlist |
| **Day 20** | អភិវឌ្ឍ `NotificationsScreen` (72px Header, Tabs, Real Alerts, Mark All Read) | Notification center |
| **Day 21** | សរសេរ និងដំណើរការតេស្តទាំង ៦ ឯកសារ + `flutter analyze` | Tests ជាប់ ១០០% |

---

## 5. លក្ខណៈវិនិច្ឆ័យផ្ទៀងផ្ទាត់ Week 3 (Acceptance Criteria & Tests)

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/home_redesign_test.dart` | Carousel, categories, flash deals, mood pills, និង size picker | ✅ PASS |
| `test/shop_redesign_test.dart` | Search + sort, lookbook, color swatches, red heart, និង Grid/List toggle | ✅ PASS |
| `test/catalog_test.dart` | Product catalog loading និង `LocalbrandApp` rendering | ✅ PASS |
| `test/mongodb_contract_test.dart` | JSON schema contract ជាមួយ MongoDB `/api/products` | ✅ PASS |
| `test/notifications_screen_test.dart` | 72px header, category filters, alert feed, និង mark all read | ✅ PASS |
| `test/header_and_persistence_test.dart` | Header consistency និង Scoped Persistence តាមគណនី | ✅ PASS |

---

⬅️ មុន៖ [[Week 2 — Auth, Splash & Profile|Week-2-Auth-Splash-Profile]] | 🏠 [[Home]] | បន្ទាប់៖ [[Week 4 — Cart, Vouchers, Checkout & KHQR|Week-4-Cart-Vouchers-Checkout-KHQR]] ➡️
