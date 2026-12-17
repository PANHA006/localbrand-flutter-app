# Week 4 — Cart, Vouchers, 4-Level Address, Checkout & Bakong KHQR

**រយៈពេល**៖ សប្តាហ៍ទី ៤ (Day 22 – Day 28)  
**គោលដៅស្នូល (Weekly Objective)**៖ បញ្ចប់ដំណើរការទិញទំនិញពេញលេញ ពីកន្ត្រកទំនិញ (`CartScreen`), គូប៉ុងបញ្ចុះតម្លៃ (`VouchersScreen`), អាសយដ្ឋានកម្ពុជា ៤ កម្រិត (`Offline Gazetteer`), វិធីទូទាត់ប្រាក់ (`PaymentMethodsScreen`), ការបញ្ជាទិញ (`CheckoutScreen`), រហូតដល់ការស្កេន និងផ្ទៀងផ្ទាត់ **Bakong KHQR** (`KhqrPaymentScreen`)។

---

## 1. លំហូរការទិញ និងទូទាត់ប្រាក់ (Checkout & KHQR Polling Flow)

```mermaid
sequenceDiagram
    participant User
    participant Cart as CartScreen / Vouchers
    participant Checkout as CheckoutScreen
    participant API as Express Backend (/api/orders)
    participant KHQR as KhqrPaymentScreen (3s Poll)

    User->>Cart: Adjust qty & apply promo/voucher
    User->>Checkout: Tap "ទូទាត់" (Checkout)
    Checkout->>Checkout: Select Saved Address + VET/J&T + KHQR/COD
    User->>API: Tap "បញ្ជាក់ការកុម្ម៉ង់" (POST /api/orders)
    API-->>KHQR: Return Order + KHQR Payload (qrDataUrl, md5, expiresAt)
    loop Every 3 seconds (KhqrPollInterval)
        KHQR->>API: GET /api/payments/check/:orderNumber
        API-->>KHQR: pending / paid / expired
    end
    KHQR-->>User: Show KhqrSuccessSheet ("បង់ប្រាក់ជោគជ័យ!") -> /orders
```

---

## 2. រចនាសម្ព័ន្ធឯកសារក្នុង Week 4 (Module Breakdown)

```text
lib/features/
├── cart/
│   ├── cart_screen.dart                   # Free-shipping progress, clean item cards, promo, cross-sell
│   └── cart_provider.dart                 # CartNotifier (add, remove, increment, decrement, promo, clear)
├── checkout/
│   ├── checkout_screen.dart               # Step 1 Address, Step 2 VET/J&T, Step 3 KHQR/ABA/ACLEDA/COD
│   ├── khqr_payment_screen.dart           # 72px header, polling state machine, bank grid, regenerate/cancel
│   ├── checkout_service.dart              # POST /orders, checkPayment, regenerateKhqr, cancelPayment
│   ├── payment_models.dart                # KhqrPayload, PaymentCheckResult, PaymentCheckState
│   └── widgets/
│       ├── khqr_ticket_card.dart          # Bakong red header, USD/KHR, copyable order chip, corner-bracket QR
│       ├── khqr_status_line.dart          # Status indicator & countdown timer
│       └── khqr_success_sheet.dart        # "បង់ប្រាក់ជោគជ័យ!" modal bottom sheet + Track Order button
└── settings/
    ├── vouchers_screen.dart               # Perforated coupon tickets, redeem code, VIP bonus
    ├── addresses_screen.dart              # Saved Cambodian addresses CRUD (Scoped Persistence)
    ├── payment_methods_screen.dart        # Saved Visa/Mastercard/UnionPay + KHQR/ABA/ACLEDA links
    ├── data/
    │   └── cambodia_geo_repository.dart   # Offline 4-level gazetteer loader (cambodia_gazetteer.json)
    └── widgets/
        ├── address_form_screen.dart       # Label TextField + 4-level cascading Province->Village pickers
        └── card_form_screen.dart          # Live interactive virtual bank card preview
```

---

## 3. លម្អិតមុខងារសំខាន់ៗ (Detailed Specifications)

### 3.1 `CartScreen` & `VouchersScreen`
- **`CartScreen`**៖
  - Header (`កន្ត្រក`, item count pill, `សម្អាតទាំងអស់` confirmation sheet)។
  - Free-Shipping Progress Card (គោលដៅ `$50.00` — VET `$2.00` / J&T `$2.50`)។
  - Clean Cart Item Cards (កម្ពស់រូបសមាមាត្រ, Ellipsis លើឈ្មោះទំនិញវែង, Circular `−` / `+` Steppers)។
  - Promo Code (`WELCOME10`, `LOCAL20`), `សង្ខេបការកុម្ម៉ង់`, Cross-Sell Shelf, និង Sticky Checkout Bar។
- **`VouchersScreen`**៖
  - កាតគូប៉ុងរចនាបថ Perforated Ticket (Active, Free Shipping, Used, Expired) ជាមួយ Welcome Vouchers សម្រាប់អ្នកប្រើថ្មី និង Blue+ VIP `$8.00`។
  - Redeem Code ថ្មី, ចម្លងកូដ (`ចម្លងកូដ`), និងចុចប្រើភ្លាមៗ (`ប្រើឥឡូវ`)។

### 3.2 4-Level Cambodia Address & Saved Payment Cards
- **Offline Cambodia Gazetteer (`cambodia_geo_repository.dart`)**៖
  - ផ្ទុកទិន្នន័យពី `assets/data/cambodia_gazetteer.json` ប្រើ Offline ១០០% (២៥ រាជធានី/ខេត្ត → ស្រុក/ខណ្ឌ → ឃុំ/សង្កាត់ → ភូមិ)។
  - រក្សាទុកក្នុង `ScopedPersistence` តាមគណនី User ដើម្បីកុំឱ្យបាត់ពេល Refresh ឬ Logout/Login វិញ។
- **`PaymentMethodsScreen` & `CardFormScreen`**៖
  - រក្សាទុកកាត Visa / Mastercard / UnionPay ច្រើនសន្លឹកក្នុង Local Scoped Storage, Live Card Preview, កំណត់ Default Card, និង PCI-DSS Level 1 Security Notice (មិនរក្សាទុក CVV)។

### 3.3 `CheckoutScreen` & `KhqrPaymentScreen` (Bakong Ticket Redesign)
- **`CheckoutScreen`**៖
  - Step 01 (`ព័ត៌មានដឹកជញ្ជូន`)៖ បង្ហាញ Default Saved Address + ប៊ូតុង `ផ្លាស់ប្តូរ` បើក Bottom Sheet ជ្រើសអាសយដ្ឋាន។
  - Step 02 (`ក្រុមហ៊ុនដឹកជញ្ជូន`)៖ ជ្រើស **VET Express** ឬ **J&T Express** ជាមួយ Badge `ឥតគិតថ្លៃ` ពេលគ្រប់លក្ខខណ្ឌ។
  - Step 03 (`វិធីទូទាត់ប្រាក់`)៖ **KHQR**, **ABA Bank**, **ACLEDA**, ឬ **COD**។
- **`KhqrPaymentScreen`**៖
  - ក្បាលទំព័រ `72px` (`×`, `បង់ប្រាក់តាម KHQR`, `Instant Bakong & Bank Transfer`, Shield Icon)។
  - **`KhqrTicketCard`**： ក្បាលក្រហម Bakong (`KHQR • Member of Bakong • USD ($)`), ឈ្មោះហាង, ទឹកប្រាក់ដិត (`$` + `≈ ៛`), លេខកុម្ម៉ង់អាចចុចចម្លង, បន្ទាត់ដាច់ៗ, ស៊ុម QR, ប៊ូតុង `រក្សាទុករូបភាព QR (Save QR)` + `ចម្លងលេខកូដ`។
  - **Progress & Bank Quick-Launch**៖ Countdown `LinearProgressIndicator`, ជួរជ្រើស App ធនាគារ (`ABA`, `ACLEDA`, `Wing`, `Bakong`), ប៊ូតុង `ខ្ញុំបានបង់រួច — ពិនិត្យឥឡូវ`, `បង្កើត QR ថ្មី`, `បោះបង់ការបង់ប្រាក់`។
  - **`KhqrSuccessSheet`**៖ លោតឡើងដោយស្វ័យប្រវត្តិពេល `paid` (`បង់ប្រាក់ជោគជ័យ!`) ជាមួយប៊ូតុង `តាមដានការកុម្ម៉ង់ (Track Order)`។

---

## 4. ផែនការការងារប្រចាំថ្ងៃក្នុង Week 4 (Daily Schedule)

| ថ្ងៃ | កិច្ចការអនុវត្ត (Tasks) | លទ្ធផល (Output) |
| :--- | :--- | :--- |
| **Day 22** | អភិវឌ្ឍ `CartScreen` & `CartNotifier` (Free-shipping bar, Steppers, Promo, Cross-sell) | Cart UI & State |
| **Day 23** | អភិវឌ្ឍ `VouchersScreen` (Perforated tickets, Redeem, VIP bonus, New user vouchers) | Voucher wallet |
| **Day 24** | សរសេរ `CambodiaGeoRepository`, `AddressesScreen`, និង `AddressFormScreen` (4-level Offline) | 4-level Cambodia address |
| **Day 25** | អភិវឌ្ឍ `PaymentMethodsScreen` & `CardFormScreen` (Live virtual card + Scoped storage) | Payment cards management |
| **Day 26** | អភិវឌ្ឍ `CheckoutScreen` (Saved address sync, VET/J&T Express, Payment options) | Express checkout flow |
| **Day 27** | រចនា និងសរសេរ `KhqrPaymentScreen`, `KhqrTicketCard`, និង `KhqrSuccessSheet` (3s Poll) | Bakong KHQR Ticket UI |
| **Day 28** | សរសេរ និងដំណើរការតេស្តទាំង ៨ ឯកសារ + `flutter analyze` | Tests ជាប់ ១០០% |

---

## 5. លក្ខណៈវិនិច្ឆ័យផ្ទៀងផ្ទាត់ Week 4 (Acceptance Criteria & Tests)

| Test File | អ្វីដែលបានផ្ទៀងផ្ទាត់ | ស្ថានភាព |
| :--- | :--- | :--- |
| `test/cart_test.dart` | Cart add/remove/quantity/subtotal/promo calculations | ✅ PASS |
| `test/cart_redesign_test.dart` | Free-shipping progress, circular steppers, cross-sell | ✅ PASS |
| `test/vouchers_screen_test.dart` | 72px header, redeem code, VIP banner, coupon tickets | ✅ PASS |
| `test/cambodia_data_test.dart` | 25 provinces, carriers, currency formatting | ✅ PASS |
| `test/address_form_test.dart` | Offline 4-level Gazetteer (25 provinces → villages) & Pickers | ✅ PASS |
| `test/payment_methods_test.dart` | PaymentMethodsScreen (KHQR, ABA, ACLEDA, PCI notice) & CardForm | ✅ PASS |
| `test/checkout_test.dart` | Checkout screen submission & carrier/payment selection | ✅ PASS |
| `test/khqr_payment_screen_test.dart` | `KhqrTicketCard`, Bakong header, ABA button, `បង់ប្រាក់ជោគជ័យ!` sheet | ✅ PASS |

---

⬅️ មុន៖ [[Week 3 — Discovery (Home, Shop, Wishlist)|Week-3-Discovery-Home-Shop-Wishlist]] | 🏠 [[Home]] | បន្ទាប់៖ [[Week 5 — Orders, 4-Concept Testing & Release|Week-5-Orders-Testing-Release]] ➡️
