import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/constants/app_constants.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/brand_logo.dart';
import 'package:nakhla_store/shared/widgets/firebase_status_banner.dart';

class StorefrontShell extends ConsumerStatefulWidget {
  const StorefrontShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StorefrontShell> createState() => _StorefrontShellState();
}

class _StorefrontShellState extends ConsumerState<StorefrontShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String? _openMegaMenu;

  void _navigate(String route) {
    setState(() => _openMegaMenu = null);
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
    context.go(route);
  }

  void _showSearchDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Search Nakhla & Co.'),
          content: SizedBox(
            width: 440,
            child: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search dates, pistachio, granola, gift boxes...',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (query) {
                Navigator.of(dialogContext).pop();
                final q = Uri.encodeQueryComponent(query.trim());
                context.go('${RoutePaths.shop}${q.isEmpty ? '' : '?q=$q'}');
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Search',
              compact: true,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                final q = Uri.encodeQueryComponent(controller.text.trim());
                context.go('${RoutePaths.shop}${q.isEmpty ? '' : '?q=$q'}');
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final user = ref.watch(currentUserProvider);
    final cartCount = ref.watch(storeProvider.select((s) => s.cartItemCount));
    final announcement = ref.watch(
      storeProvider.select((s) => s.settings.announcementText),
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.warmCream,
      drawer: isDesktop ? null : _buildMobileDrawer(context, user?.displayName),
      body: Column(
        children: [
          const FirebaseStatusBanner(),
          _AnnouncementBar(
            text: announcement,
            onTap: () => _navigate(RoutePaths.shop),
          ),
          _StorefrontHeader(
            isDesktop: isDesktop,
            openMegaMenu: _openMegaMenu,
            isSignedIn: user != null,
            isStaffOrAdmin: user?.isStaffOrAdmin ?? false,
            cartCount: cartCount,
            onToggleMegaMenu: (menu) {
              setState(() {
                _openMegaMenu = _openMegaMenu == menu ? null : menu;
              });
            },
            onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
            onNavigate: _navigate,
            onSearch: _showSearchDialog,
          ),
          if (isDesktop && _openMegaMenu != null)
            _DesktopMegaMenu(
              menuKey: _openMegaMenu!,
              onNavigate: _navigate,
              onClose: () => setState(() => _openMegaMenu = null),
            ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  widget.child,
                  _StorefrontFooter(onNavigate: _navigate),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDrawer(BuildContext context, String? userName) {
    return Drawer(
      backgroundColor: AppColors.warmCream,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BrandLogo(
                    compact: true,
                    onTap: () => _navigate(RoutePaths.home),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(),
            _DrawerItem(
              label: 'Home',
              icon: Icons.home_outlined,
              onTap: () => _navigate(RoutePaths.home),
            ),
            _DrawerItem(
              label: 'Shop All',
              icon: Icons.storefront_outlined,
              onTap: () => _navigate(RoutePaths.shop),
            ),
            _DrawerItem(
              label: 'Make Your Own Box',
              icon: Icons.card_giftcard_outlined,
              onTap: () => _navigate(RoutePaths.boxBuilder),
            ),
            _DrawerItem(
              label: 'Bundles',
              icon: Icons.inventory_2_outlined,
              onTap: () => _navigate(RoutePaths.bundles),
            ),
            _DrawerItem(
              label: 'Granola',
              icon: Icons.breakfast_dining_outlined,
              onTap: () => _navigate('${RoutePaths.shop}?category=granola'),
            ),
            _DrawerItem(
              label: 'Seeds',
              icon: Icons.spa_outlined,
              onTap: () => _navigate('${RoutePaths.shop}?category=seeds'),
            ),
            _DrawerItem(
              label: 'Gift Boxes',
              icon: Icons.redeem_outlined,
              onTap: () => _navigate('${RoutePaths.shop}?category=gift-boxes'),
            ),
            _DrawerItem(
              label: 'Corporate Gifting',
              icon: Icons.business_center_outlined,
              onTap: () => _navigate(RoutePaths.corporate),
            ),
            _DrawerItem(
              label: 'Wedding Favours',
              icon: Icons.favorite_border,
              onTap: () => _navigate(RoutePaths.wedding),
            ),
            _DrawerItem(
              label: 'About Us',
              icon: Icons.info_outline,
              onTap: () => _navigate(RoutePaths.about),
            ),
            _DrawerItem(
              label: 'Track Order',
              icon: Icons.local_shipping_outlined,
              onTap: () => _navigate(RoutePaths.trackOrder),
            ),
            const Divider(),
            _DrawerItem(
              label: userName != null ? 'Account ($userName)' : 'Sign In',
              icon: Icons.person_outline,
              onTap: () => _navigate(
                userName != null ? RoutePaths.account : RoutePaths.login,
              ),
            ),
            _DrawerItem(
              label: 'Wishlist',
              icon: Icons.favorite_outline,
              onTap: () => _navigate(RoutePaths.wishlist),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.deepBurgundy, size: 20),
      title: Text(label, style: Theme.of(context).textTheme.titleSmall),
      onTap: onTap,
    );
  }
}

class _AnnouncementBar extends StatelessWidget {
  const _AnnouncementBar({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        color: AppColors.deepBurgundy,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 9,
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.warmCream,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _StorefrontHeader extends StatelessWidget {
  const _StorefrontHeader({
    required this.isDesktop,
    required this.openMegaMenu,
    required this.isSignedIn,
    required this.isStaffOrAdmin,
    required this.cartCount,
    required this.onToggleMegaMenu,
    required this.onOpenDrawer,
    required this.onNavigate,
    required this.onSearch,
  });

  final bool isDesktop;
  final String? openMegaMenu;
  final bool isSignedIn;
  final bool isStaffOrAdmin;
  final int cartCount;
  final ValueChanged<String> onToggleMegaMenu;
  final VoidCallback onOpenDrawer;
  final ValueChanged<String> onNavigate;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmCream,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ResponsiveContainer(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? AppSpacing.lg : AppSpacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            if (!isDesktop) ...[
              IconButton(
                tooltip: 'Menu',
                onPressed: onOpenDrawer,
                icon: const Icon(Icons.menu, color: AppColors.chocolateBrown),
              ),
              const SizedBox(width: 4),
            ],
            BrandLogo(
              compact: !isDesktop,
              onTap: () => onNavigate(RoutePaths.home),
            ),
            if (isDesktop) ...[
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    _NavLink(
                      label: 'Home',
                      onTap: () => onNavigate(RoutePaths.home),
                    ),
                    _NavLink(
                      label: 'Shop',
                      hasDropdown: true,
                      isOpen: openMegaMenu == 'shop',
                      onTap: () => onToggleMegaMenu('shop'),
                    ),
                    _NavLink(
                      label: 'Make Your Own Box',
                      onTap: () => onNavigate(RoutePaths.boxBuilder),
                    ),
                    _NavLink(
                      label: 'Bundles',
                      onTap: () => onNavigate(RoutePaths.bundles),
                    ),
                    _NavLink(
                      label: 'Gifting',
                      hasDropdown: true,
                      isOpen: openMegaMenu == 'gifting',
                      onTap: () => onToggleMegaMenu('gifting'),
                    ),
                    _NavLink(
                      label: 'About',
                      onTap: () => onNavigate(RoutePaths.about),
                    ),
                  ],
                ),
              ),
            ] else
              const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isStaffOrAdmin && isDesktop) ...[
                  SecondaryButton(
                    label: 'Admin',
                    icon: Icons.dashboard_outlined,
                    compact: true,
                    onPressed: () => onNavigate(RoutePaths.admin),
                  ),
                  const SizedBox(width: 8),
                ],
                AppIconCircleButton(
                  icon: Icons.search,
                  tooltip: 'Search',
                  onPressed: onSearch,
                ),
                const SizedBox(width: 8),
                if (isDesktop) ...[
                  AppIconCircleButton(
                    icon: Icons.favorite_border,
                    tooltip: 'Wishlist',
                    onPressed: () => onNavigate(RoutePaths.wishlist),
                  ),
                  const SizedBox(width: 8),
                  AppIconCircleButton(
                    icon: isSignedIn ? Icons.person : Icons.person_outline,
                    tooltip: isSignedIn ? 'My Account' : 'Sign In',
                    onPressed: () => onNavigate(
                      isSignedIn ? RoutePaths.account : RoutePaths.login,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                AppIconCircleButton(
                  icon: Icons.shopping_bag_outlined,
                  tooltip: 'Cart',
                  badgeCount: cartCount,
                  onPressed: () => onNavigate(RoutePaths.cart),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.onTap,
    this.hasDropdown = false,
    this.isOpen = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool hasDropdown;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: isOpen
            ? AppColors.deepBurgundy
            : AppColors.chocolateBrown,
        backgroundColor: isOpen ? AppColors.warmBeige : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.pillRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          if (hasDropdown) ...[
            const SizedBox(width: 2),
            Icon(
              isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 16,
            ),
          ],
        ],
      ),
    );
  }
}

class _DesktopMegaMenu extends StatelessWidget {
  const _DesktopMegaMenu({
    required this.menuKey,
    required this.onNavigate,
    required this.onClose,
  });

  final String menuKey;
  final ValueChanged<String> onNavigate;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final isShop = menuKey == 'shop';
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.pureWhite,
        border: Border(bottom: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.card,
      ),
      child: ResponsiveContainer(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isShop ? 'SHOP BY CATEGORY' : 'LUXURY GIFTING',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (isShop) ...[
                    _MegaLink(
                      'Shop All Products',
                      () => onNavigate(RoutePaths.shop),
                    ),
                    _MegaLink(
                      'Stuffed Dates — By Box',
                      () => onNavigate('${RoutePaths.shop}?category=dates'),
                    ),
                    _MegaLink(
                      'Stuffed Dates — By Flavour',
                      () => onNavigate('${RoutePaths.shop}?view=flavours'),
                    ),
                    _MegaLink(
                      'Artisanal Granola',
                      () => onNavigate('${RoutePaths.shop}?category=granola'),
                    ),
                    _MegaLink(
                      'Seed Cycling Kits',
                      () => onNavigate('${RoutePaths.shop}?category=seeds'),
                    ),
                  ] else ...[
                    _MegaLink(
                      'Luxury Gift Boxes',
                      () =>
                          onNavigate('${RoutePaths.shop}?category=gift-boxes'),
                    ),
                    _MegaLink(
                      'Corporate Gifting (Custom Logo)',
                      () => onNavigate(RoutePaths.corporate),
                    ),
                    _MegaLink(
                      'Wedding & Nikah Favours',
                      () => onNavigate(RoutePaths.wedding),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isShop ? 'CURATED & CUSTOM' : 'NEED ASSISTANCE?',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (isShop) ...[
                    _MegaLink(
                      'Make Your Own Box',
                      () => onNavigate(RoutePaths.boxBuilder),
                    ),
                    _MegaLink(
                      'Value Bundles',
                      () => onNavigate(RoutePaths.bundles),
                    ),
                    _MegaLink(
                      'Bestsellers',
                      () => onNavigate('${RoutePaths.shop}?bestseller=true'),
                    ),
                  ] else ...[
                    _MegaLink(
                      'Track Your Order',
                      () => onNavigate(RoutePaths.trackOrder),
                    ),
                    _MegaLink(
                      'Frequently Asked Questions',
                      () => onNavigate(RoutePaths.faqs),
                    ),
                    _MegaLink(
                      'Our Craft & Story',
                      () => onNavigate(RoutePaths.about),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 300,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.warmBeige,
                borderRadius: AppRadii.lgRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DESIGN YOUR OWN BOX',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pick 6, 12, 20, or 24 handcrafted chocolate dates in your favourite flavours.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.chocolateBrown,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Build a Box',
                    compact: true,
                    onPressed: () => onNavigate(RoutePaths.boxBuilder),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Close menu',
              onPressed: onClose,
              icon: const Icon(Icons.close, color: AppColors.mutedCocoa),
            ),
          ],
        ),
      ),
    );
  }
}

class _MegaLink extends StatelessWidget {
  const _MegaLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.smRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _StorefrontFooter extends StatelessWidget {
  const _StorefrontFooter({required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return Container(
      color: AppColors.deepBurgundy,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.xxl,
              runSpacing: AppSpacing.xl,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 320,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BrandLogo(
                        onDark: true,
                        onTap: () => onNavigate(RoutePaths.home),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Handcrafted gourmet chocolate-stuffed dates, small-batch granola, and bespoke gifting boxes delivered fresh across Pakistan.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.warmBeige,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'WhatsApp: ${AppConstants.whatsappDisplay}\nEmail: ${AppConstants.supportEmail}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.softSand,
                        ),
                      ),
                    ],
                  ),
                ),
                _FooterColumn(
                  title: 'Shop',
                  links: [
                    ('Shop All', () => onNavigate(RoutePaths.shop)),
                    (
                      'Make Your Own Box',
                      () => onNavigate(RoutePaths.boxBuilder),
                    ),
                    ('Bundles', () => onNavigate(RoutePaths.bundles)),
                    (
                      'Granola',
                      () => onNavigate('${RoutePaths.shop}?category=granola'),
                    ),
                    (
                      'Seeds',
                      () => onNavigate('${RoutePaths.shop}?category=seeds'),
                    ),
                  ],
                ),
                _FooterColumn(
                  title: 'Gifting',
                  links: [
                    (
                      'Luxury Gift Boxes',
                      () =>
                          onNavigate('${RoutePaths.shop}?category=gift-boxes'),
                    ),
                    (
                      'Corporate Gifting',
                      () => onNavigate(RoutePaths.corporate),
                    ),
                    ('Wedding Favours', () => onNavigate(RoutePaths.wedding)),
                  ],
                ),
                _FooterColumn(
                  title: 'Customer Care',
                  links: [
                    ('Track Order', () => onNavigate(RoutePaths.trackOrder)),
                    ('My Account', () => onNavigate(RoutePaths.account)),
                    ('About Us', () => onNavigate(RoutePaths.about)),
                    ('FAQs', () => onNavigate(RoutePaths.faqs)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const Divider(color: Color(0x40F2E7D5)),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: AppSpacing.xs,
              spacing: AppSpacing.lg,
              children: [
                Text(
                  '© ${DateTime.now().year} Nakhla & Co. All rights reserved. Cash on delivery available across Pakistan.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.softSand),
                ),
                Text(
                  '100% Halal Ingredients · Fresh Small-Batch Production in Lahore',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.softSand),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.softSand,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (label, onTap) in links)
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.warmCream),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
