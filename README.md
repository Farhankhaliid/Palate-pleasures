# Nakhla & Co. — Premium Food & Gifting E-Commerce Platform

A complete, responsive **Flutter Web + Firebase** e-commerce platform and operations admin dashboard for artisanal chocolate-stuffed dates, small-batch granola, seed cycling kits, custom gift boxes, corporate gifting, and wedding favours.

- **Target Market**: Pakistan (`PKR`, English)
- **Platform**: Flutter Web (Material 3) + Cloud Firestore, Auth, Storage, Cloud Functions, App Check & Hosting
- **Architecture**: Feature-first Clean Architecture with Riverpod & GoRouter

---

## Features

### Customer Storefront
- **Dynamic CMS Homepage**: Announcement bar, sticky responsive header with interactive desktop mega-menu & mobile drawer, hero banner, bestsellers, categories, featured collections, chocolate dates & wellness showcases, brand story, gift boxes, custom box builder promo, video testimonials, verified reviews, FAQs, newsletter signup, and footer.
- **Shop & Catalog**: Search, category & collection filtering, price range slider, bestseller/featured/in-stock toggles, sorting, pagination, and wishlist.
- **Product Detail Page (PDP)**: Multi-view gallery with zoom dialog, dynamic variant selector (updating price, SKU, and live stock), quantity stepper, Add to Cart & Buy Now, ingredients/allergens/nutrition/storage accordions, customer reviews with submission form, and related products.
- **Interactive Custom Box Builder (`/make-your-own-box`)**: Choose box capacity (6, 12, 20, 24 dates), select per-flavour quantities or Chef's Assortment, live capacity bar, inventory validation, live allergen warnings, packaging options, gift card message, live pricing, and edit-from-cart support.
- **Bundles, Corporate Gifting & Wedding Favours**: Curated savings bundles, interactive corporate logo quote estimator, and wedding/Nikah favour configurator linked directly to admin enquiry pipelines.
- **Cart, Checkout & Order Tracking**: Persistent cart, coupon validation (`WELCOME10`, `GIFT500`), guest checkout, Pakistan delivery fields, COD (with automatic rule enforcement), Bank Transfer (extra 10% prepaid bonus + receipt reference), Easypaisa, JazzCash, idempotency protection against duplicate orders, and order tracking by Order ID.

### Admin Dashboard (`/admin`)
Role-protected (`staff`, `manager`, `admin`) responsive operations console with 23 sections:
- **Overview**: Live KPIs, date-range filters, recent orders, low-stock alerts, and top-selling products chart.
- **Catalog & Inventory**: Products CRUD (create/edit/duplicate/delete/publish/bestseller), Categories, Collections, Flavours, Variants, Box Builder config, Bundles, and variant-level stock adjustments preventing negative stock.
- **Orders, Customers & Payments**: Search & status filtering across all 12 order statuses with full status history, courier & tracking entry, invoice dialog, payment verification, refunds, and customer directory.
- **Gifting, CMS & Settings**: Corporate & Wedding enquiry quotation pipelines, live Homepage CMS editor, coupon management, review moderation, shipping/media/staff/business settings, and one-click Firestore catalog seeding.
- **Analytics, Reports & Production**: Financial P&L separating Gross Revenue, COGS, Courier Costs, Operating Expenses, Gross Profit, and Estimated Net Profit, CSV export, expense logging, and production batch cost tracking.

### Firebase Backend
- **Security Rules**: Strict role-based rules in `firestore.rules` and `storage.rules` (clients cannot modify order totals or payment verification status; `/admin` blocked from search indexing via `web/robots.txt` and `firebase.json` headers).
- **Cloud Functions (`functions/src/index.ts`)**: Trusted TypeScript callables for `createOrder` (idempotent, transactional stock reservation, price & coupon validation), `updateOrderStatus`, `setUserRole`, and `healthCheck`.

---

## Project Structure

```text
lib/
├── app/            # MaterialApp, GoRouter & Material 3 design system
├── core/           # Firebase bootstrap, providers, PKR formatter, validators, responsive helpers
├── domain/models/  # Strongly typed immutable models
├── data/           # Repositories & realistic Nakhla & Co. seed catalog
├── shared/widgets/ # Reusable UI components, Storefront shell, Product cards
├── features/       # Customer storefront features (home, products, box_builder, cart, checkout, etc.)
└── admin/          # Responsive /admin shell and all 23 dashboard modules
functions/          # Firebase Cloud Functions (TypeScript)
web/                # SEO metadata, Open Graph, robots.txt, sitemap.xml
test/               # Unit, workflow, and widget tests
```

---

## Getting Started

### Prerequisites
- Flutter stable (`>= 3.44`) & Dart (`>= 3.12`)
- Node.js (`>= 22`) for Firebase Cloud Functions
- Firebase CLI (`npm i -g firebase-tools`) & FlutterFire CLI (`dart pub global activate flutterfire_cli`) for live Firebase deployment

### Run Locally (Immediate Preview)
```bash
flutter pub get
flutter run -d chrome
```

### Run Tests & Build Web
```bash
dart format lib test
flutter analyze
flutter test
flutter build web
```

### Connect Live Firebase / Emulator Suite
1. Configure your Firebase project:
   ```bash
   flutterfire configure
   ```
2. Run against the local Firebase Emulator Suite:
   ```bash
   firebase emulators:start
   flutter run -d chrome --dart-define=USE_FIREBASE_EMULATORS=true
   ```
3. Build & deploy rules, indexes, functions, and hosting:
   ```bash
   cd functions && npm install && npm run build && cd ..
   flutter build web
   firebase deploy
   ```

---

## Documentation
- [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md) — Reference UX & visual analysis
- [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) — Clean Architecture, routing & Firebase checklist
- [FIRESTORE_SCHEMA.md](FIRESTORE_SCHEMA.md) — Complete Firestore collections, indexes & Storage schema
- [DEVELOPMENT_PLAN.md](DEVELOPMENT_PLAN.md) — 8-milestone delivery roadmap
