import 'package:flutter/material.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/domain/models/product_model.dart';

/// Displays an uploaded product image (Firebase Storage URL) when available,
/// or a bespoke artisanal packaging illustration matching the product's palette.
class ProductVisual extends StatelessWidget {
  const ProductVisual({
    super.key,
    required this.title,
    required this.subtitle,
    required this.accentHex,
    this.imageUrl = '',
    this.productType = ProductType.dates,
    this.aspectRatio = 1,
    this.borderRadius = AppRadii.lgRadius,
  });

  final String title;
  final String subtitle;
  final int accentHex;
  final String imageUrl;
  final ProductType productType;
  final double aspectRatio;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final accent = Color(accentHex);

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _ArtisanalFallback(
                  title: title,
                  subtitle: subtitle,
                  accent: accent,
                  productType: productType,
                ),
              )
            : _ArtisanalFallback(
                title: title,
                subtitle: subtitle,
                accent: accent,
                productType: productType,
              ),
      ),
    );
  }
}

class _ArtisanalFallback extends StatelessWidget {
  const _ArtisanalFallback({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.productType,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final ProductType productType;

  @override
  Widget build(BuildContext context) {
    final icon = switch (productType) {
      ProductType.dates => Icons.bakery_dining_outlined,
      ProductType.granola => Icons.breakfast_dining_outlined,
      ProductType.seeds => Icons.spa_outlined,
      ProductType.giftBox => Icons.redeem_outlined,
      ProductType.bundle => Icons.layers_outlined,
      ProductType.customBox => Icons.card_giftcard_outlined,
    };

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.warmBeige,
            accent.withValues(alpha: 0.14),
            AppColors.warmCream,
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -28,
            right: -28,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.08),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.pureWhite.withValues(alpha: 0.92),
              borderRadius: AppRadii.mdRadius,
              border: Border.all(color: accent.withValues(alpha: 0.25)),
              boxShadow: AppShadows.subtle,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.warmCream, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  'NAKHLA & CO.',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: accent,
                    letterSpacing: 1.8,
                    fontSize: 9.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.chocolateBrown,
                    height: 1.25,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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
