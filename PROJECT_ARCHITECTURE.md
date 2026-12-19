# Project Architecture — Nakhla & Co. (Flutter Web + Firebase)

## 1. Brand Identity
- **Brand Name**: Nakhla & Co.
- **Positioning**: Premium artisanal chocolate-stuffed dates, honey & protein granola, seed cycling blends, luxury gift boxes, corporate gifting, and wedding favours.
- **Target Market**: Pakistan (`PKR`, English).
- **Platform**: Flutter Web (Material 3) with responsive Desktop, Tablet, and Mobile layouts.

---

## 2. Architectural Principles
- **Feature-First Clean Architecture**: Each customer feature and admin module is isolated under `lib/features/` or `lib/admin/` with clear separation between presentation (widgets/controllers), domain (entities/interfaces), and data (Firestore/Storage/Functions repositories).
- **No Direct Firebase Calls in UI**: Widgets only interact with Riverpod providers/notifiers, which delegate to repositories and services.
- **Server-Side Authority for Sensitive Operations**: Order creation, price calculation, coupon validation, inventory reservation/release, payment verification, order status transitions, refund recording, and admin RBAC elevation execute via Firebase Cloud Functions (`functions/src/`).
- **Emulator-First & Graceful Unconfigured Mode**: The app supports Firebase Emulator Suite out of the box and surfaces clear configuration diagnostics when live Firebase credentials are not yet provisioned.

---

## 3. Directory Structure

```text
/Users/mac/projects/Usama/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart          # FlutterFire configuration (placeholder until configured)
│   ├── app/
│   │   ├── app.dart                   # Root MaterialApp.router
│   │   ├── router/
│   │   │   ├── app_router.dart        # GoRouter with storefront + /admin guards
│   │   │   └── route_names.dart       # Typed route path constants
│   │   └── theme/
│   │       ├── app_colors.dart        # Warm cream, chocolate brown, deep burgundy palette
│   │       ├── app_typography.dart    # Playfair Display + Plus Jakarta Sans scale
│   │       ├── app_spacing.dart       # Spacing, radii, shadows, responsive breakpoints
│   │       └── app_theme.dart         # Material 3 ThemeData
│   ├── core/
│   │   ├── config/
│   │   │   └── firebase_config.dart   # Firebase init, App Check, Emulator wiring
│   │   ├── constants/
│   │   │   └── app_constants.dart     # Brand metadata, currency, Pakistan cities
│   │   ├── errors/
│   │   │   └── app_exception.dart     # Typed domain & infrastructure exceptions
│   │   ├── providers/
│   │   │   └── firebase_providers.dart# Auth, Firestore, Storage, Functions providers
│   │   └── utils/
│   │       ├── currency_formatter.dart# PKR formatting helpers
│   │       ├── responsive.dart        # Breakpoint helpers (mobile/tablet/desktop)
│   │       └── validators.dart        # Pakistan phone, email, required field validators
│   ├── domain/
│   │   └── models/                    # Strongly typed immutable Dart models
│   ├── data/
│   │   └── repositories/              # Firestore/Storage/Functions repository implementations
│   ├── shared/
│   │   └── widgets/                   # Design system: buttons, cards, badges, dialogs,
│   │                                  # storefront shell (header/mega-menu/footer), inputs
│   ├── features/
│   │   ├── auth/                      # Login, Register, Forgot Password, AuthController
│   │   ├── home/                      # Dynamic CMS-backed Homepage
│   │   ├── products/                  # Shop catalog, filters, PDP, gallery, variants
│   │   ├── collections/               # Collection landing views
│   │   ├── box_builder/               # Interactive Make Your Own Box
│   │   ├── bundles/                   # Curated Bundles
│   │   ├── cart/                      # Persistent Cart + Guest-to-User merge
│   │   ├── checkout/                  # Guest & User Checkout, COD/Bank/Easypaisa/JazzCash
│   │   ├── orders/                    # Order confirmation & Order Tracker
│   │   ├── account/                   # Profile, Addresses, Orders, Wishlist, Reviews
│   │   ├── wishlist/                  # Saved items
│   │   ├── reviews/                   # Product reviews & verified ratings
│   │   ├── corporate/                 # Corporate gifting quote & enquiry form
│   │   └── wedding/                   # Wedding favours configurator & enquiry form
│   └── admin/
│       ├── shell/                     # Admin responsive sidebar, topbar, breadcrumbs, RBAC guard
│       ├── dashboard/                 # Overview KPIs & charts from live Firestore data
│       ├── products/                  # Products, Variants, Flavours, Bundles CRUD
│       ├── categories/                # Categories & Collections CRUD
│       ├── inventory/                 # Variant stock, reservations, adjustments, history
│       ├── orders/                    # Order lifecycle, status timeline, invoices, tracking
│       ├── customers/                 # Customer directory & order summary
│       ├── payments/                  # Receipt verification & refund management
│       ├── shipping/                  # City zones, delivery rates, courier config
│       ├── coupons/                   # Coupon & promotion rules
│       ├── cms/                       # Homepage sections, banners, FAQs, media library
│       ├── analytics/                 # Sales, conversion, top products analytics
│       ├── reports/                   # Financial P&L, expenses, production costs, CSV export
│       ├── staff/                     # Staff roles & permissions
│       └── settings/                  # Business settings, bank accounts, WhatsApp, policies
├── functions/                         # Firebase Cloud Functions (TypeScript)
│   ├── package.json
│   ├── tsconfig.json
│   └── src/
│       ├── index.ts
│       ├── checkout.ts                # Price/coupon/stock validation & transactional order creation
│       ├── inventory.ts               # Reserve / release stock helpers
│       ├── orders.ts                  # Status transitions, history, notifications
│       ├── payments.ts                # Admin payment verification & refunds
│       ├── analytics.ts               # Aggregated dashboard metrics
│       └── auth.ts                    # Role-based custom claims sync
├── web/
│   ├── index.html                     # SEO meta tags, Open Graph, fonts, JSON-LD hooks
│   ├── robots.txt                     # Disallow /admin, allow storefront
│   └── sitemap.xml                    # Storefront sitemap
├── firebase.json
├── firestore.rules
├── firestore.indexes.json
└── storage.rules
```

---

## 4. State Management & Navigation

- **Riverpod (`flutter_riverpod`)**:
  - `authStateProvider`: Streams Firebase Auth user + Firestore profile/role claims.
  - Feature-scoped `AsyncNotifier` / `Notifier` controllers for Cart, Box Builder, Catalog Filters, Checkout, and Admin CRUD views.
  - Repository providers cleanly overridable in unit and widget tests (`ProviderScope(overrides: [...])`).
- **GoRouter (`go_router`)**:
  - Path-based URL strategy (`usePathUrlStrategy()`) for clean SEO-friendly URLs (`/shop`, `/product/:slug`, `/make-your-own-box`, `/admin/orders`).
  - `ShellRoute` for Storefront (Announcement Bar + Sticky Header + Footer) and separate `ShellRoute` for Admin Dashboard (Sidebar + Topbar + Breadcrumbs).
  - Route redirect guard protecting `/admin/*` (requires authenticated staff/admin role) and `/account/*` (requires authenticated user).

---

## 5. SEO & Future SSR Readiness
- Clean semantic URLs, dynamic `<title>` and meta description updates per route via web interop, `robots.txt` blocking `/admin`, `sitemap.xml`, and JSON-LD structured data helpers.
- Because Flutter Web renders via CanvasKit/Wasm, all catalog, CMS, and SEO metadata live in Firestore with clean slugs so a lightweight SSR/prerender landing layer (e.g., Cloud Run / Next.js / Firebase App Hosting) can be added later without changing the backend schema or admin CMS.

---

## 6. Missing Firebase Configuration Checklist
Before deploying to production, the following project-specific items must be supplied by the project owner:
1. **Firebase Project & FlutterFire CLI**: Run `flutterfire configure` to replace placeholder values in `lib/firebase_options.dart` and `.firebaserc`.
2. **Firebase CLI**: Install `firebase-tools` (`npm i -g firebase-tools`) to deploy rules, indexes, functions, and hosting, or run the Firebase Emulator Suite locally.
3. **Firebase App Check**: Configure reCAPTCHA v3 / Enterprise site key for Web in Firebase Console and pass via `--dart-define=RECAPTCHA_SITE_KEY=...`.
4. **Cloud Messaging (FCM)**: Configure Web Push VAPID key in Firebase Console.
5. **Initial Super Admin Account**: Provision the first admin user via Firebase Console or the bootstrap script/Cloud Function.
6. **Payment Gateway (Optional)**: If enabling online card/wallet gateways (e.g., PayFast / Safepay / JazzCash API), configure merchant keys in Cloud Functions secrets (`firebase functions:secrets:set`). Manual Bank Transfer, Easypaisa, JazzCash manual transfer, and COD work out of the box.
