import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/catalog_models.dart';
import 'package:nakhla_store/domain/models/product_model.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:uuid/uuid.dart';

class AdminProductsScreen extends ConsumerWidget {
  const AdminProductsScreen({super.key});

  void _openProductEditor(
    BuildContext context,
    WidgetRef ref, {
    ProductModel? existing,
  }) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final slugCtrl = TextEditingController(text: existing?.slug ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? 'NK-NEW-01');
    final priceCtrl = TextEditingController(
      text: '${existing?.regularPricePkr ?? 2200}',
    );
    final saleCtrl = TextEditingController(
      text: existing?.salePricePkr?.toString() ?? '',
    );
    final descCtrl = TextEditingController(
      text: existing?.shortDescription ?? '',
    );
    var categoryId = existing?.categoryId ?? 'cat_dates';
    var isPublished = existing?.isPublished ?? true;
    var isBestseller = existing?.isBestseller ?? false;
    var isFeatured = existing?.isFeatured ?? false;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Create Product' : 'Edit Product'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Product Title',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: slugCtrl,
                    decoration: const InputDecoration(labelText: 'URL Slug'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: skuCtrl,
                          decoration: const InputDecoration(labelText: 'SKU'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Regular Price (PKR)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: saleCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Sale Price (PKR)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Short Description',
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: isPublished,
                    title: const Text('Published on Storefront'),
                    onChanged: (v) => setDialogState(() => isPublished = v),
                  ),
                  SwitchListTile(
                    value: isBestseller,
                    title: const Text('Mark as Bestseller'),
                    onChanged: (v) => setDialogState(() => isBestseller = v),
                  ),
                  SwitchListTile(
                    value: isFeatured,
                    title: const Text('Featured Product'),
                    onChanged: (v) => setDialogState(() => isFeatured = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Save Product',
              compact: true,
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                final regPrice = int.tryParse(priceCtrl.text.trim()) ?? 2000;
                final salePrice = int.tryParse(saleCtrl.text.trim());
                final id =
                    existing?.id ?? 'prod_${const Uuid().v4().substring(0, 8)}';
                final slug = slugCtrl.text.trim().isNotEmpty
                    ? slugCtrl.text.trim()
                    : title.toLowerCase().replaceAll(
                        RegExp(r'[^a-z0-9]+'),
                        '-',
                      );

                final model =
                    (existing ??
                            ProductModel(
                              id: id,
                              title: title,
                              slug: slug,
                              shortDescription: descCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              categoryId: categoryId,
                              regularPricePkr: regPrice,
                              sku: skuCtrl.text.trim(),
                              variants: [
                                ProductVariantModel(
                                  id: 'var_$id',
                                  productId: id,
                                  title: 'Standard Pack',
                                  sku: skuCtrl.text.trim(),
                                  regularPricePkr: regPrice,
                                  salePricePkr: salePrice,
                                  availableStock: 25,
                                ),
                              ],
                            ))
                        .copyWith(
                          title: title,
                          slug: slug,
                          shortDescription: descCtrl.text.trim(),
                          regularPricePkr: regPrice,
                          salePricePkr: salePrice,
                          sku: skuCtrl.text.trim(),
                          isPublished: isPublished,
                          isBestseller: isBestseller,
                          isFeatured: isFeatured,
                        );
                ref.read(storeProvider.notifier).upsertProduct(model);
                Navigator.of(dialogCtx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(storeProvider.select((s) => s.products));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            Text(
              'Product Catalog (${products.length})',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            PrimaryButton(
              label: 'New Product',
              icon: Icons.add,
              compact: true,
              onPressed: () => _openProductEditor(context, ref),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final p in products)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: AppRadii.mdRadius,
              border: Border.all(color: AppColors.borderLight),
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
                          p.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        AppBadge(
                          label: p.isPublished ? 'Published' : 'Draft',
                          variant: p.isPublished
                              ? BadgeVariant.success
                              : BadgeVariant.neutral,
                        ),
                        if (p.isBestseller)
                          const AppBadge(
                            label: 'Bestseller',
                            variant: BadgeVariant.gold,
                          ),
                      ],
                    ),
                    Text(
                      'SKU: ${p.sku} · ${CurrencyFormatter.formatPkr(p.effectivePricePkr)} · Stock: ${p.totalAvailableStock}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined, size: 19),
                      onPressed: () =>
                          _openProductEditor(context, ref, existing: p),
                    ),
                    IconButton(
                      tooltip: 'Duplicate',
                      icon: const Icon(Icons.copy_outlined, size: 19),
                      onPressed: () {
                        final copyId =
                            'prod_${const Uuid().v4().substring(0, 6)}';
                        ref
                            .read(storeProvider.notifier)
                            .upsertProduct(
                              ProductModel(
                                id: copyId,
                                title: '${p.title} (Copy)',
                                slug: '${p.slug}-copy',
                                shortDescription: p.shortDescription,
                                description: p.description,
                                categoryId: p.categoryId,
                                regularPricePkr: p.regularPricePkr,
                                salePricePkr: p.salePricePkr,
                                sku: '${p.sku}-CP',
                                isPublished: false,
                              ),
                            );
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: AppColors.error,
                      ),
                      onPressed: () =>
                          ref.read(storeProvider.notifier).deleteProduct(p.id),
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

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(storeProvider.select((s) => s.categories));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Categories (${categories.length})',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            PrimaryButton(
              label: 'Add Category',
              icon: Icons.add,
              compact: true,
              onPressed: () {
                final nameCtrl = TextEditingController();
                final descCtrl = TextEditingController();
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('New Category'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Name'),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: descCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                      PrimaryButton(
                        label: 'Create',
                        compact: true,
                        onPressed: () {
                          final n = nameCtrl.text.trim();
                          if (n.isEmpty) return;
                          final slug = n.toLowerCase().replaceAll(
                            RegExp(r'[^a-z0-9]+'),
                            '-',
                          );
                          ref
                              .read(storeProvider.notifier)
                              .upsertCategory(
                                CategoryModel(
                                  id: 'cat_$slug',
                                  name: n,
                                  slug: slug,
                                  description: descCtrl.text.trim(),
                                  displayOrder: categories.length + 1,
                                ),
                              );
                          Navigator.of(ctx).pop();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final cat in categories)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: SwitchListTile(
              title: Text(cat.name),
              subtitle: Text('/${cat.slug} · ${cat.description}'),
              value: cat.isActive,
              onChanged: (v) => ref
                  .read(storeProvider.notifier)
                  .upsertCategory(cat.copyWith(isActive: v)),
            ),
          ),
      ],
    );
  }
}

class AdminFlavoursScreen extends ConsumerWidget {
  const AdminFlavoursScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flavours = ref.watch(storeProvider.select((s) => s.flavours));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date Flavours & Box Builder Pricing (${flavours.length})',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final flv in flavours)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: SwitchListTile(
              title: Text(
                '${flv.name} (${CurrencyFormatter.formatPkr(flv.pricePerPiecePkr)} / date)',
              ),
              subtitle: Text(
                'Stock: ${flv.stockPieces} pcs · ${flv.caloriesPerPiece} kcal · Allergens: ${flv.allergens.join(', ')}',
              ),
              value: flv.isAvailable,
              onChanged: (v) => ref
                  .read(storeProvider.notifier)
                  .upsertFlavour(flv.copyWith(isAvailable: v)),
            ),
          ),
      ],
    );
  }
}

class AdminSimpleCatalogListScreen extends ConsumerWidget {
  const AdminSimpleCatalogListScreen({super.key, required this.mode});

  final String mode; // 'collections' | 'variants' | 'box_builder' | 'bundles'

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);

    if (mode == 'collections') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Collections (${store.collections.length})',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final c in store.collections)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(c.name),
                subtitle: Text('/${c.slug} · ${c.description}'),
                trailing: AppBadge(
                  label: c.isFeatured ? 'Featured' : 'Standard',
                  variant: c.isFeatured
                      ? BadgeVariant.gold
                      : BadgeVariant.neutral,
                ),
              ),
            ),
        ],
      );
    }

    if (mode == 'box_builder') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Custom Box Builder Configurations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final box in store.boxConfigurations)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${box.name} (${box.capacity} dates)'),
                subtitle: Text(
                  'Base: ${CurrencyFormatter.formatPkr(box.basePricePkr)} · Customization Fee: ${CurrencyFormatter.formatPkr(box.customizationFeePkr)} · ${box.packagingOptions.length} packaging options',
                ),
                trailing: AppBadge(
                  label: box.isActive ? 'Active' : 'Inactive',
                  variant: BadgeVariant.success,
                ),
              ),
            ),
        ],
      );
    }

    if (mode == 'bundles') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bundles (${store.bundles.length})',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final b in store.bundles)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(b.title),
                subtitle: Text(b.includedItemsSummary.join(' + ')),
                trailing: Text(
                  '${CurrencyFormatter.formatPkr(b.bundlePricePkr)} (Save ${CurrencyFormatter.formatPkr(b.savingsPkr)})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
        ],
      );
    }

    // variants
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Variants',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final p in store.products)
          for (final v in p.variants)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${p.title} — ${v.title}'),
                subtitle: Text(
                  'SKU: ${v.sku} · Cost: ${CurrencyFormatter.formatPkr(v.costPricePkr)}',
                ),
                trailing: Text(
                  CurrencyFormatter.formatPkr(v.effectivePricePkr),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
      ],
    );
  }
}
