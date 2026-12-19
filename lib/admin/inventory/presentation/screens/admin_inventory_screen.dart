import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';

class AdminInventoryScreen extends ConsumerWidget {
  const AdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(storeProvider.select((s) => s.products));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Variant-Level Inventory Management',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          'Adjust stock levels in real time. Negative stock is prevented automatically.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final p in products)
          for (final v in p.variants)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: AppRadii.mdRadius,
                border: Border.all(
                  color: v.isLowStock ? AppColors.error : AppColors.borderLight,
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          Text(
                            '${p.title} — ${v.title}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          if (v.isLowStock)
                            const AppBadge(
                              label: 'LOW STOCK',
                              variant: BadgeVariant.error,
                            ),
                        ],
                      ),
                      Text(
                        'SKU: ${v.sku} · Available: ${v.availableStock} · Reserved: ${v.reservedStock} · Sold: ${v.soldQuantity}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: v.availableStock > 0
                            ? () => ref
                                  .read(storeProvider.notifier)
                                  .adjustVariantStock(p.id, v.id, -1)
                            : null,
                        child: const Text('-1'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => ref
                            .read(storeProvider.notifier)
                            .adjustVariantStock(p.id, v.id, 10),
                        child: const Text('+10 Restock'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
