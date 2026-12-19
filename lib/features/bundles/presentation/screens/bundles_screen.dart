import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/product_model.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/product_visual.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class BundlesScreen extends ConsumerWidget {
  const BundlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundles = ref.watch(
      storeProvider.select((s) => s.bundles.where((b) => b.isActive).toList()),
    );

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            kicker: 'Curated Pairings',
            title: 'Value Bundles & Gift Sets',
            subtitle:
                'Pair our handcrafted chocolate dates with small-batch granola and seed cycling kits for effortless savings.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = Responsive.isMobile(context) ? 1 : 3;
              const gap = AppSpacing.md;
              final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final bundle in bundles)
                    SizedBox(
                      width: width,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite,
                          borderRadius: AppRadii.lgRadius,
                          border: Border.all(color: AppColors.borderLight),
                          boxShadow: AppShadows.card,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Stack(
                              children: [
                                ProductVisual(
                                  title: bundle.title,
                                  subtitle:
                                      '${bundle.includedItemsSummary.length} Curated Items',
                                  accentHex: bundle.accentHex,
                                  productType: ProductType.bundle,
                                  aspectRatio: 1.3,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(AppRadii.lg),
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: AppBadge(
                                    label: bundle.badgeText,
                                    variant: BadgeVariant.success,
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bundle.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    bundle.description,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  for (final item
                                      in bundle.includedItemsSummary)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline,
                                            size: 16,
                                            color: AppColors.success,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              item,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: AppSpacing.md),
                                  Wrap(
                                    spacing: 10,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        CurrencyFormatter.formatPkr(
                                          bundle.bundlePricePkr,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                              color: AppColors.deepBurgundy,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      Text(
                                        CurrencyFormatter.formatPkr(
                                          bundle.regularTotalPkr,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  PrimaryButton(
                                    label: 'Add Bundle to Cart',
                                    icon: Icons.shopping_bag_outlined,
                                    fullWidth: true,
                                    onPressed: () {
                                      ref
                                          .read(storeProvider.notifier)
                                          .addBundleToCart(bundle);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${bundle.title} added to cart!',
                                          ),
                                          action: SnackBarAction(
                                            label: 'Cart',
                                            textColor: AppColors.softSand,
                                            onPressed: () =>
                                                context.go(RoutePaths.cart),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
