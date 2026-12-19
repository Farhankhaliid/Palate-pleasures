import 'package:flutter/material.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.kicker,
    this.subtitle,
    this.onDark = false,
    this.alignment = CrossAxisAlignment.center,
    this.trailing,
  });

  final String title;
  final String? kicker;
  final String? subtitle;
  final bool onDark;
  final CrossAxisAlignment alignment;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textAlign = alignment == CrossAxisAlignment.center
        ? TextAlign.center
        : TextAlign.start;

    final headerCol = Column(
      crossAxisAlignment: alignment,
      children: [
        if (kicker != null) ...[
          Text(
            kicker!.toUpperCase(),
            textAlign: textAlign,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: onDark ? AppColors.softSand : AppColors.artisanGold,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Text(
          title,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: onDark ? AppColors.warmCream : AppColors.chocolateBrown,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              subtitle!,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: onDark ? AppColors.warmBeige : AppColors.mutedCocoa,
              ),
            ),
          ),
        ],
      ],
    );

    if (trailing == null) return headerCol;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [headerCol, trailing!],
    );
  }
}
