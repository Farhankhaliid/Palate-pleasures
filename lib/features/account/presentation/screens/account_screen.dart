import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: AppRadii.xlRadius,
          border: Border.all(color: AppColors.borderLight),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? 'My Account',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppBadge(
                      label: (user?.role.name ?? 'customer').toUpperCase(),
                      variant: BadgeVariant.gold,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SecondaryButton(
                      label: 'Sign Out',
                      icon: Icons.logout,
                      compact: true,
                      onPressed: () async {
                        await ref
                            .read(authControllerProvider.notifier)
                            .signOut();
                        if (context.mounted) {
                          context.go(RoutePaths.home);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                if (user?.isStaffOrAdmin ?? false)
                  PrimaryButton(
                    label: 'Open Admin Dashboard',
                    icon: Icons.dashboard_outlined,
                    onPressed: () => context.go(RoutePaths.admin),
                  ),
                SecondaryButton(
                  label: 'Track an Order',
                  icon: Icons.local_shipping_outlined,
                  onPressed: () => context.go(RoutePaths.trackOrder),
                ),
                SecondaryButton(
                  label: 'Wishlist',
                  icon: Icons.favorite_outline,
                  onPressed: () => context.go(RoutePaths.wishlist),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
