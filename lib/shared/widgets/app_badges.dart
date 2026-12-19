import 'package:flutter/material.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';

enum BadgeVariant { burgundy, gold, success, warning, error, neutral }

class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.burgundy,
    this.icon,
  });

  final String label;
  final BadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      BadgeVariant.burgundy => (AppColors.deepBurgundy, AppColors.pureWhite),
      BadgeVariant.gold => (AppColors.softGoldTint, AppColors.chocolateBrown),
      BadgeVariant.success => (AppColors.successTint, AppColors.success),
      BadgeVariant.warning => (AppColors.warningTint, AppColors.warning),
      BadgeVariant.error => (AppColors.errorTint, AppColors.error),
      BadgeVariant.neutral => (AppColors.warmBeige, AppColors.chocolateBrown),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.pillRadius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: fg, letterSpacing: 0.4),
          ),
        ],
      ),
    );
  }
}
