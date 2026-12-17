# Week 4 — Cart, Vouchers, Cambodia Address, Checkout & KHQR Payment

## គោលដៅប្រចាំសប្តាហ៍ (Weekly Goal)
បង្កើតប្រព័ន្ធកន្ត្រកទំនិញ, គូប៉ុងបញ្ចុះតម្លៃ, អាសយដ្ឋានកម្ពុជា ៤ កម្រិត, ការជ្រើសក្រុមហ៊ុនដឹកជញ្ជូន (VET & J&T), និងការបង់ប្រាក់តាម **Bakong KHQR**។

---

## កិច្ចការដែលបានអនុវត្ត (Deliverables)
1. **Shopping Cart (`lib/features/cart/cart_screen.dart`, `cart_provider.dart`)**:
   - Header ជាមួយចំនួនទំនិញ និងប៊ូតុង `សម្អាតទាំងអស់`។
   - Free-Shipping Progress Card (គោលដៅ `$50.00`)។
   - Cart Item Cards ស្អាត, Circular `−` / `+` Quantity Steppers, Promo Code Input (`WELCOME10`, `LOCAL20`), Order Summary និង Cross-Sell Shelf។
2. **My Vouchers (`lib/features/settings/vouchers_screen.dart`)**:
   - កាតគូប៉ុងរចនាបថ Perforated Ticket, Redeem Code ថ្មី, Claim VIP Bonus, និងប្រើគូប៉ុងភ្លាមៗក្នុង Cart/Checkout។
3. **4-Level Cambodia Address (`lib/features/settings/addresses_screen.dart`, `address_form_screen.dart`)**:
   - ទិន្នន័យ `assets/data/cambodia_gazetteer.json` ប្រើ Offline ១០០% (រាជធានី/ខេត្ត ២៥ → ស្រុក/ខណ្ឌ → ឃុំ/សង្កាត់ → ភូមិ)។
   - Scoped Persistence តាមគណនី User ដើម្បីរក្សាទុកអាសយដ្ឋានជានិច្ច។
4. **Checkout & Bakong KHQR (`lib/features/checkout/`)**:
   - `CheckoutScreen`: ជ្រើសអាសយដ្ឋាន, ក្រុមហ៊ុនដឹកជញ្ជូន (VET Express / J&T Express), និងវិធីទូទាត់ (KHQR, ABA, ACLEDA, Visa/Cards, COD)។
   - `KhqrPaymentScreen`, `KhqrTicketCard`, `KhqrSuccessSheet`: កាត KHQR Ticket ក្បាលក្រហម Bakong, ចម្លងលេខកុម្ម៉ង់/កូដ QR, ម៉ោងរាប់ថយក្រោយ + Progress Bar, Bank Quick-Launch (`ABA`, `ACLEDA`, `Wing`, `Bakong`), Live Polling (`3s`), និង Bottom Sheet `បង់ប្រាក់ជោគជ័យ!`។

---

## ការផ្ទៀងផ្ទាត់ប្រចាំសប្តាហ៍
- `cart_test.dart` & `cart_redesign_test.dart`: តេស្ត Cart Calculations, Promo, និង Steppers។
- `address_form_test.dart` & `cambodia_data_test.dart`: តេស្ត 25 Provinces + 4-Level Cascading Pickers Offline។
- `checkout_test.dart`, `payment_methods_test.dart`, និង `khqr_payment_screen_test.dart`: តេស្ត Checkout, KHQR Ticket, Polling, និង Success Sheet។
