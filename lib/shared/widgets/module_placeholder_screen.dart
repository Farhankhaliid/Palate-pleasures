import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';

class ModuleFoundationScreen extends StatelessWidget {
  const ModuleFoundationScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.milestone,
    this.isAdmin = false,
  });

  final String title;
  final String subtitle;
  final String milestone;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final card = Container(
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
          AppBadge(label: milestone, variant: BadgeVariant.gold),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
          SecondaryButton(
            label: isAdmin ? 'Back to Admin Overview' : 'Back to Home',
            icon: Icons.arrow_back,
            onPressed: () =>
                context.go(isAdmin ? RoutePaths.admin : RoutePaths.home),
          ),
        ],
      ),
    );

    if (isAdmin) return card;
    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: card,
    );
  }
}
