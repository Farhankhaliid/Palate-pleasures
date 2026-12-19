import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/admin/cms/presentation/screens/admin_gifting_and_cms_screens.dart';
import 'package:nakhla_store/admin/dashboard/presentation/screens/admin_overview_screen.dart';
import 'package:nakhla_store/admin/inventory/presentation/screens/admin_inventory_screen.dart';
import 'package:nakhla_store/admin/orders/presentation/screens/admin_orders_screen.dart';
import 'package:nakhla_store/admin/products/presentation/screens/admin_catalog_screens.dart';
import 'package:nakhla_store/admin/reports/presentation/screens/admin_reports_and_ops_screens.dart';
import 'package:nakhla_store/admin/shell/admin_shell.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/features/account/presentation/screens/account_screen.dart';
import 'package:nakhla_store/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nakhla_store/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:nakhla_store/features/auth/presentation/screens/login_screen.dart';
import 'package:nakhla_store/features/auth/presentation/screens/register_screen.dart';
import 'package:nakhla_store/features/box_builder/presentation/screens/box_builder_screen.dart';
import 'package:nakhla_store/features/bundles/presentation/screens/bundles_screen.dart';
import 'package:nakhla_store/features/cart/presentation/screens/cart_screen.dart';
import 'package:nakhla_store/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:nakhla_store/features/corporate/presentation/screens/corporate_gifting_screen.dart';
import 'package:nakhla_store/features/home/presentation/screens/home_screen.dart';
import 'package:nakhla_store/features/home/presentation/screens/info_pages.dart';
import 'package:nakhla_store/features/orders/presentation/screens/track_order_screen.dart';
import 'package:nakhla_store/features/products/presentation/screens/product_detail_screen.dart';
import 'package:nakhla_store/features/products/presentation/screens/shop_screen.dart';
import 'package:nakhla_store/features/wedding/presentation/screens/wedding_favours_screen.dart';
import 'package:nakhla_store/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:nakhla_store/shared/widgets/storefront_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final currentUser = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: RoutePaths.home,
    redirect: (context, state) {
      final path = state.uri.path;
      final isSignedIn = currentUser != null;
      final isStaffOrAdmin = currentUser?.isStaffOrAdmin ?? false;

      if (path.startsWith(RoutePaths.account) && !isSignedIn) {
        return '${RoutePaths.login}?redirect=${Uri.encodeQueryComponent(path)}';
      }

      if (path.startsWith(RoutePaths.admin)) {
        if (!isSignedIn) {
          return '${RoutePaths.login}?redirect=${Uri.encodeQueryComponent(path)}';
        }
        if (!isStaffOrAdmin) {
          return RoutePaths.home;
        }
      }

      return null;
    },
    routes: [
      // Customer Storefront Shell
      ShellRoute(
        builder: (context, state, child) => StorefrontShell(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: RoutePaths.login,
            builder: (context, state) =>
                LoginScreen(redirectTo: state.uri.queryParameters['redirect']),
          ),
          GoRoute(
            path: RoutePaths.register,
            builder: (context, state) => const RegisterScreen(),
          ),
          GoRoute(
            path: RoutePaths.forgotPassword,
            builder: (context, state) => const ForgotPasswordScreen(),
          ),
          GoRoute(
            path: RoutePaths.account,
            builder: (context, state) => const AccountScreen(),
          ),
          GoRoute(
            path: RoutePaths.shop,
            builder: (context, state) => ShopScreen(
              initialCategory: state.uri.queryParameters['category'],
              initialCollection: state.uri.queryParameters['collection'],
              initialQuery: state.uri.queryParameters['q'],
              initialBestseller:
                  state.uri.queryParameters['bestseller'] == 'true',
            ),
          ),
          GoRoute(
            path: RoutePaths.productDetail,
            builder: (context, state) =>
                ProductDetailScreen(slug: state.pathParameters['slug'] ?? ''),
          ),
          GoRoute(
            path: RoutePaths.boxBuilder,
            builder: (context, state) => BoxBuilderScreen(
              editingCartItemId: state.uri.queryParameters['edit'],
            ),
          ),
          GoRoute(
            path: RoutePaths.bundles,
            builder: (context, state) => const BundlesScreen(),
          ),
          GoRoute(
            path: RoutePaths.cart,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: RoutePaths.checkout,
            builder: (context, state) => const CheckoutScreen(),
          ),
          GoRoute(
            path: RoutePaths.wishlist,
            builder: (context, state) => const WishlistScreen(),
          ),
          GoRoute(
            path: RoutePaths.trackOrder,
            builder: (context, state) => TrackOrderScreen(
              initialOrderNumber: state.uri.queryParameters['order'],
            ),
          ),
          GoRoute(
            path: RoutePaths.corporate,
            builder: (context, state) => const CorporateGiftingScreen(),
          ),
          GoRoute(
            path: RoutePaths.wedding,
            builder: (context, state) => const WeddingFavoursScreen(),
          ),
          GoRoute(
            path: RoutePaths.about,
            builder: (context, state) => const AboutScreen(),
          ),
          GoRoute(
            path: RoutePaths.faqs,
            builder: (context, state) => const FaqsScreen(),
          ),
        ],
      ),

      // Admin Dashboard Shell (All 23 Sections Functional)
      ShellRoute(
        builder: (context, state, child) =>
            AdminShell(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: RoutePaths.admin,
            builder: (context, state) => const AdminOverviewScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminProducts,
            builder: (context, state) => const AdminProductsScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminCategories,
            builder: (context, state) => const AdminCategoriesScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminCollections,
            builder: (context, state) =>
                const AdminSimpleCatalogListScreen(mode: 'collections'),
          ),
          GoRoute(
            path: RoutePaths.adminFlavours,
            builder: (context, state) => const AdminFlavoursScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminVariants,
            builder: (context, state) =>
                const AdminSimpleCatalogListScreen(mode: 'variants'),
          ),
          GoRoute(
            path: RoutePaths.adminBoxBuilder,
            builder: (context, state) =>
                const AdminSimpleCatalogListScreen(mode: 'box_builder'),
          ),
          GoRoute(
            path: RoutePaths.adminBundles,
            builder: (context, state) =>
                const AdminSimpleCatalogListScreen(mode: 'bundles'),
          ),
          GoRoute(
            path: RoutePaths.adminInventory,
            builder: (context, state) => const AdminInventoryScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminOrders,
            builder: (context, state) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminCustomers,
            builder: (context, state) => const AdminCustomersScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminPayments,
            builder: (context, state) => const AdminPaymentsScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminShipping,
            builder: (context, state) =>
                const AdminSettingsScreen(section: 'shipping'),
          ),
          GoRoute(
            path: RoutePaths.adminCoupons,
            builder: (context, state) => const AdminCouponsScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminReviews,
            builder: (context, state) => const AdminReviewsScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminCorporate,
            builder: (context, state) => const AdminCorporateEnquiriesScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminWedding,
            builder: (context, state) => const AdminWeddingEnquiriesScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminMedia,
            builder: (context, state) =>
                const AdminSettingsScreen(section: 'media'),
          ),
          GoRoute(
            path: RoutePaths.adminCms,
            builder: (context, state) => const AdminCmsScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminAnalytics,
            builder: (context, state) => const AdminAnalyticsReportsScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminExpenses,
            builder: (context, state) => const AdminExpensesAndBatchesScreen(),
          ),
          GoRoute(
            path: RoutePaths.adminStaff,
            builder: (context, state) =>
                const AdminSettingsScreen(section: 'staff'),
          ),
          GoRoute(
            path: RoutePaths.adminSettings,
            builder: (context, state) =>
                const AdminSettingsScreen(section: 'settings'),
          ),
        ],
      ),
    ],
  );
});
