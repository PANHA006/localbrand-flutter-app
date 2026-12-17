# Week 3 — Product Discovery (Home, Shop, Wishlist & Notifications)

## គោលដៅប្រចាំសប្តាហ៍ (Weekly Goal)
រចនា និងអភិវឌ្ឍមុខងារស្វែងរក និងរកមើលទំនិញឱ្យមានសោភ័ណភាពទាក់ទាញ គាំទ្រភាសាខ្មែរ/អង់គ្លេស និង Sync ទិន្នន័យទំនិញពី MongoDB Catalog។

---

## កិច្ចការដែលបានអនុវត្ត (Deliverables)
1. **Home Screen (`lib/features/products/home_screen.dart`)**:
   - Branded Header (`localbrand.` + Notification Bell + Profile Avatar)។
   - Swipeable Multi-Color Hero Carousel ៣ សន្លឹក។
   - Color-Coded Category Cards (`ទាំងអស់`, `សម្លៀកបំពាក់`, `ស្បែកជើង`, `គ្រឿងតុបតែង`) និង Style Mood Pills (`ក្រោម $15`, `ម៉ូដថ្មី`, `បញ្ចុះតម្លៃ`)។
   - Flash Deals Shelf (`បញ្ចុះតម្លៃពិសេស`) ជាមួយ Stock Bars និង Quick-View Size Picker Bottom Sheet។
2. **Shop Catalog (`lib/features/products/shop_screen.dart`, `product_repository.dart`)**:
   - Search Bar + Sort Pill (`ពេញនិយម`) + Filter Sheet (Max Price Slider, Color Swatches) + Grid/List View Toggle។
   - ទាញទំនិញពី `GET /api/products` ជាមួយ Offline/Cache Fallback។
3. **Wishlist (`lib/features/wishlist/wishlist_screen.dart`)**:
   - រក្សាទុកទំនិញដែលចូលចិត្ត (Red Heart Icon) ជាមួយ Scoped Persistence តាម User និងអាចបន្ថែមចូល Cart ភ្លាមៗ។
4. **Notifications (`lib/features/notifications/notifications_screen.dart`)**:
   - ក្បាលទំព័រ `72px`, Category Filter Tabs, Unread Badge Counter, Mark All Read, និងការបង្ហាញដំណឹងពិតពីការកុម្ម៉ង់/ប្រូម៉ូសិន។

---

## ការផ្ទៀងផ្ទាត់ប្រចាំសប្តាហ៍
- `home_redesign_test.dart` & `shop_redesign_test.dart`: តេស្ត Carousel, Flash Deals, Filters, និង Grid/List Toggle។
- `catalog_test.dart` & `mongodb_contract_test.dart`: តេស្ត Catalog Loading និង API Data Contract។
- `notifications_screen_test.dart`: តេស្ត Header, Filters, Feed, និង Mark All Read។
