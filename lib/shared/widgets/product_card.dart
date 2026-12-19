import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/product_model.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/product_visual.dart';

class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWishlisted = ref.watch(
      storeProvider.select((s) => s.wishlistProductIds.contains(product.id)),
    );
    final discountPct = CurrencyFormatter.discountPercent(
      product.regularPricePkr,
      product.salePricePkr,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              InkWell(
                onTap: () => context.go('/product/${product.slug}'),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
                child: ProductVisual(
                  title: product.title,
                  subtitle: product.packSubtitle,
                  accentHex: product.accentHex,
                  imageUrl: product.images.isNotEmpty
                      ? product.images.first
                      : '',
                  productType: product.productType,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadii.lg),
                  ),
                ),
              ),
              if (product.badgeText.isNotEmpty || discountPct > 0)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (product.badgeText.isNotEmpty)
                        AppBadge(
                          label: product.badgeText,
                          variant: BadgeVariant.burgundy,
                        ),
                      if (discountPct > 0)
                        AppBadge(
                          label: '-$discountPct%',
                          variant: BadgeVariant.success,
                        ),
                    ],
                  ),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: AppColors.pureWhite.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: isWishlisted
                        ? 'Remove from wishlist'
                        : 'Save to wishlist',
                    iconSize: 18,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 34,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: isWishlisted
                          ? AppColors.deepBurgundy
                          : AppColors.mutedCocoa,
                    ),
                    onPressed: () => ref
                        .read(storeProvider.notifier)
                        .toggleWishlist(product.id),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: AppColors.artisanGold,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${product.ratingAverage.toStringAsFixed(1)} (${product.ratingCount})',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.chocolateBrown,
                      ),
                    ),
                    const Spacer(),
                    if (!product.inStock)
                      const AppBadge(
                        label: 'Out of Stock',
                        variant: BadgeVariant.error,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => context.go('/product/${product.slug}'),
                  child: Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(height: 1.25),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.shortDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      CurrencyFormatter.formatPkr(product.effectivePricePkr),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.deepBurgundy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (product.hasDiscount)
                      Text(
                        CurrencyFormatter.formatPkr(product.regularPricePkr),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: product.inStock ? 'Add to Cart' : 'Sold Out',
                  icon: Icons.shopping_bag_outlined,
                  fullWidth: true,
                  compact: true,
                  onPressed: product.inStock
                      ? () {
                          ref
                              .read(storeProvider.notifier)
                              .addProductToCart(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.title} added to cart.'),
                              action: SnackBarAction(
                                label: 'View Cart',
                                textColor: AppColors.softSand,
                                onPressed: () => context.go('/cart'),
                              ),
                            ),
                          );
                        }
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
