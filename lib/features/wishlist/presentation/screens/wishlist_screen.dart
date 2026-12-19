import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/product_card.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    final savedProducts = store.products
        .where((p) => store.wishlistProductIds.contains(p.id))
        .toList();

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            kicker: 'Saved Favourites',
            title: 'Your Wishlist (${savedProducts.length})',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (savedProducts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Column(
                  children: [
                    const Icon(Icons.favorite_border, size: 52),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'No saved items yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tap the heart icon on any product to save it for later.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: 'Explore Shop',
                      onPressed: () => context.go(RoutePaths.shop),
                    ),
                  ],
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = Responsive.productGridColumns(context);
                const gap = AppSpacing.md;
                final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final p in savedProducts)
                      SizedBox(
                        width: width,
                        child: ProductCard(product: p),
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
