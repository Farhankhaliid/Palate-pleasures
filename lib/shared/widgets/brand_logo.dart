import 'package:flutter/material.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.onDark = false,
    this.compact = false,
    this.onTap,
  });

  final bool onDark;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = onDark ? AppColors.warmCream : AppColors.chocolateBrown;
    final accentColor = onDark ? AppColors.artisanGold : AppColors.deepBurgundy;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 38,
          height: compact ? 34 : 38,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: AppRadii.mdRadius,
          ),
          alignment: Alignment.center,
          child: Text(
            'N',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.warmCream,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NAKHLA & CO.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  height: 1.1,
                ),
              ),
              if (!compact)
                Text(
                  'ARTISANAL CONFECTIONS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: onDark ? AppColors.softSand : AppColors.mutedCocoa,
                    fontSize: 9.5,
                    letterSpacing: 1.6,
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    if (onTap == null) return content;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: content),
    );
  }
}
