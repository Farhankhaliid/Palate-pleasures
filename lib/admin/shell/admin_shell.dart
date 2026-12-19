import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nakhla_store/shared/widgets/brand_logo.dart';
import 'package:nakhla_store/shared/widgets/firebase_status_banner.dart';

class _AdminNavItem {
  const _AdminNavItem(this.label, this.route, this.icon, this.group);

  final String label;
  final String route;
  final IconData icon;
  final String group;
}

const List<_AdminNavItem> _adminNavItems = [
  _AdminNavItem('Overview', RoutePaths.admin, Icons.dashboard_outlined, 'Core'),
  _AdminNavItem(
    'Orders',
    RoutePaths.adminOrders,
    Icons.receipt_long_outlined,
    'Sales',
  ),
  _AdminNavItem(
    'Customers',
    RoutePaths.adminCustomers,
    Icons.people_outline,
    'Sales',
  ),
  _AdminNavItem(
    'Payments',
    RoutePaths.adminPayments,
    Icons.payments_outlined,
    'Sales',
  ),
  _AdminNavItem(
    'Shipping',
    RoutePaths.adminShipping,
    Icons.local_shipping_outlined,
    'Sales',
  ),
  _AdminNavItem(
    'Coupons',
    RoutePaths.adminCoupons,
    Icons.confirmation_number_outlined,
    'Sales',
  ),
  _AdminNavItem(
    'Products',
    RoutePaths.adminProducts,
    Icons.inventory_2_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Categories',
    RoutePaths.adminCategories,
    Icons.category_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Collections',
    RoutePaths.adminCollections,
    Icons.collections_bookmark_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Flavours',
    RoutePaths.adminFlavours,
    Icons.icecream_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Variants',
    RoutePaths.adminVariants,
    Icons.tune_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Box Builder',
    RoutePaths.adminBoxBuilder,
    Icons.card_giftcard_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Bundles',
    RoutePaths.adminBundles,
    Icons.layers_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Inventory',
    RoutePaths.adminInventory,
    Icons.warehouse_outlined,
    'Catalog',
  ),
  _AdminNavItem(
    'Corporate Enquiries',
    RoutePaths.adminCorporate,
    Icons.business_center_outlined,
    'Gifting',
  ),
  _AdminNavItem(
    'Wedding Enquiries',
    RoutePaths.adminWedding,
    Icons.favorite_border,
    'Gifting',
  ),
  _AdminNavItem(
    'Reviews',
    RoutePaths.adminReviews,
    Icons.reviews_outlined,
    'Content',
  ),
  _AdminNavItem(
    'Media',
    RoutePaths.adminMedia,
    Icons.perm_media_outlined,
    'Content',
  ),
  _AdminNavItem(
    'Homepage CMS',
    RoutePaths.adminCms,
    Icons.web_outlined,
    'Content',
  ),
  _AdminNavItem(
    'Analytics',
    RoutePaths.adminAnalytics,
    Icons.analytics_outlined,
    'Finance',
  ),
  _AdminNavItem(
    'Expenses',
    RoutePaths.adminExpenses,
    Icons.account_balance_wallet_outlined,
    'Finance',
  ),
  _AdminNavItem('Staff', RoutePaths.adminStaff, Icons.badge_outlined, 'System'),
  _AdminNavItem(
    'Settings',
    RoutePaths.adminSettings,
    Icons.settings_outlined,
    'System',
  ),
];

class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.currentPath, required this.child});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = Responsive.isDesktop(context);
    final user = ref.watch(currentUserProvider);

    final sidebar = _AdminSidebar(
      currentPath: currentPath,
      onNavigate: (route) {
        if (!isDesktop && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        context.go(route);
      },
    );

    final activeTitle = _adminNavItems
        .firstWhere(
          (item) => item.route == currentPath,
          orElse: () => _adminNavItems.first,
        )
        .label;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      drawer: isDesktop ? null : Drawer(child: sidebar),
      body: Column(
        children: [
          const FirebaseStatusBanner(),
          Expanded(
            child: Row(
              children: [
                if (isDesktop) SizedBox(width: 260, child: sidebar),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 64,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.pureWhite,
                          border: Border(
                            bottom: BorderSide(color: AppColors.borderLight),
                          ),
                        ),
                        child: Row(
                          children: [
                            if (!isDesktop)
                              Builder(
                                builder: (ctx) => IconButton(
                                  icon: const Icon(Icons.menu),
                                  onPressed: () =>
                                      Scaffold.of(ctx).openDrawer(),
                                ),
                              ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Admin / $activeTitle',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  activeTitle,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () => context.go(RoutePaths.home),
                              icon: const Icon(
                                Icons.storefront_outlined,
                                size: 18,
                              ),
                              label: const Text('View Store'),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: AppColors.deepBurgundy,
                              child: Text(
                                (user?.displayName.isNotEmpty ?? false)
                                    ? user!.displayName[0].toUpperCase()
                                    : 'A',
                                style: const TextStyle(
                                  color: AppColors.pureWhite,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({required this.currentPath, required this.onNavigate});

  final String currentPath;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    String? lastGroup;
    return Material(
      color: AppColors.chocolateBrown,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: BrandLogo(
              onDark: true,
              compact: true,
              onTap: () => onNavigate(RoutePaths.admin),
            ),
          ),
          const Divider(color: Color(0x33F2E7D5)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              children: [
                for (final item in _adminNavItems) ...[
                  if (item.group != lastGroup) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
                      child: Text(
                        (lastGroup = item.group).toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.softSand,
                          fontSize: 10,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                  ],
                  ListTile(
                    dense: true,
                    selected: currentPath == item.route,
                    selectedTileColor: AppColors.deepBurgundy,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadii.mdRadius,
                    ),
                    leading: Icon(
                      item.icon,
                      size: 18,
                      color: currentPath == item.route
                          ? AppColors.pureWhite
                          : AppColors.warmBeige,
                    ),
                    title: Text(
                      item.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: currentPath == item.route
                            ? AppColors.pureWhite
                            : AppColors.warmCream,
                        fontWeight: currentPath == item.route
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    onTap: () => onNavigate(item.route),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
