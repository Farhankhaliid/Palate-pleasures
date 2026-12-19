# Development Plan — Nakhla & Co.

Execution is divided into 8 independently testable milestones. Every milestone concludes with `dart format`, `flutter analyze`, automated tests, and a status report before proceeding.

---

## Milestone 1: Foundation, Firebase Setup, Auth, Routing & Design System *(Current)*
- Initialize Flutter Web project in `/Users/mac/projects/Usama` with compatible stable packages (`flutter_riverpod`, `go_router`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `cloud_functions`, `firebase_app_check`, `google_fonts`, `intl`).
- Set up Firebase project files (`firebase.json`, `firestore.rules`, `firestore.indexes.json`, `storage.rules`, `functions/` TypeScript scaffold) and `lib/firebase_options.dart` + Emulator wiring.
- Build the complete **Nakhla & Co.** Material 3 design system (`AppColors`, `AppTypography`, `AppSpacing`, `AppTheme`, reusable buttons, inputs, cards, badges, dialogs, responsive helpers).
- Implement GoRouter navigation with Storefront shell, Admin shell, auth redirects, and clean URL paths.
- Implement Authentication feature (Register, Login, Logout, Forgot Password, AuthController, Firestore user profile sync, role-based access).
- Write unit and widget tests covering design system, currency/validators, auth flows, and route guards.

## Milestone 2: Customer Storefront, Homepage, Header, Footer, Shop & PDP
- Dynamic CMS-backed Homepage (all 17 required sections: announcement bar, responsive header + desktop mega-menu + mobile drawer, hero, best sellers, categories, featured collections, brand story, product range showcases, gift boxes, custom box promo, video testimonials, corporate gifting, wedding favours, customer reviews, FAQs, newsletter, footer).
- Full Shop page with category/collection/price/bestseller/featured filters, search, sort, availability, and pagination.
- Product Detail Page with multi-image gallery, zoom, video support, variant/flavour/box-size selector, quantity stepper, Add to Cart, Buy Now, ingredients/allergens/nutrition/storage/shelf-life accordions, reviews, and related products.

## Milestone 3: Product Variants, Collections, Bundles & Custom Box Builder
- Full interactive **Make Your Own Box** page: box size selection (6/12/20/24), flavour picker with quantity controls & remaining capacity bar, live pricing, allergen summary, packaging selection, gift message, inventory validation, and persistent cart integration.
- Dedicated Collections & Bundles pages.
- Seed data service (for Firebase Emulator / demo bootstrap) with realistic Pakistani gourmet dates, granola, seeds, gift boxes, and bundles.

## Milestone 4: Cart, Coupons, Checkout, Payment Methods & Cloud Functions
- Persistent Cart (local + Firestore sync, guest-to-user merge on login, custom box edit, coupon validation).
- Complete Checkout flow (Pakistan delivery fields, guest checkout, COD, Bank Transfer with receipt upload to Firebase Storage, Easypaisa, JazzCash, idempotency key to prevent duplicates).
- TypeScript Cloud Functions for trusted checkout, price/coupon validation, transactional inventory reservation/release, unique order ID generation, and order tracking.

## Milestone 5: Admin Dashboard, Products, Inventory, Customers & Orders
- Full responsive `/admin` shell with RBAC guard, sidebar, topbar, breadcrumbs, and notifications.
- Live Firestore-backed Dashboard Overview with date filters and interactive charts.
- Products, Categories, Collections, Flavours, Variants, Custom Box Builder config, and Bundles CRUD.
- Variant-level Inventory management (available, reserved, sold, low-stock alerts, adjustments, history).
- Order management (all 12 statuses, status history, courier/tracking, invoice view, payment verification, refunds) & Customer directory.

## Milestone 6: Corporate Gifting, Wedding Favours, CMS, Media & Reviews
- Customer Corporate Gifting & Wedding Favours interactive quote/enquiry pages + Admin enquiry management pipelines with quotation & status tracking.
- Homepage CMS editor, Media Library (Firebase Storage), FAQs & Pages editor, Reviews moderation, Shipping & Coupons management, Staff & Business Settings.

## Milestone 7: Analytics, Financial Reports, Production Batches & Notifications
- Financial reporting (daily/monthly revenue, product/collection/customer sales, payment methods, refunds, expenses, production/packaging/courier costs, gross & estimated net profit, CSV export).
- Production batches & ingredients cost tracking.
- Notifications center and FCM web wiring.

## Milestone 8: Security Hardening, Automated Testing, SEO & Deployment Readiness
- Comprehensive Firestore & Storage security rules verification and unit/widget/integration tests (including duplicate checkout, invalid coupons, out-of-stock, unauthorized admin access).
- SEO metadata, Open Graph, JSON-LD structured data, `robots.txt`, `sitemap.xml`, web performance polish, and deployment guide.
