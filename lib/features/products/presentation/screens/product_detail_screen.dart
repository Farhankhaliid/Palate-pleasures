import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/constants/app_constants.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/product_model.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/product_card.dart';
import 'package:nakhla_store/shared/widgets/product_visual.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedVariantIndex = 0;
  int _selectedGalleryIndex = 0;
  int _quantity = 1;

  final _reviewNameCtrl = TextEditingController();
  final _reviewTitleCtrl = TextEditingController();
  final _reviewBodyCtrl = TextEditingController();
  int _reviewRating = 5;
  String _reviewCity = 'Lahore';

  @override
  void dispose() {
    _reviewNameCtrl.dispose();
    _reviewTitleCtrl.dispose();
    _reviewBodyCtrl.dispose();
    super.dispose();
  }

  void _openZoomDialog(
    BuildContext context,
    ProductModel product,
    String viewLabel,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${product.title} — $viewLabel',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                InteractiveViewer(
                  minScale: 1,
                  maxScale: 3,
                  child: ProductVisual(
                    title: product.title,
                    subtitle: viewLabel,
                    accentHex: product.accentHex,
                    productType: product.productType,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final product = store.products
        .where((p) => p.slug == widget.slug)
        .firstOrNull;

    if (product == null) {
      return ResponsiveContainer(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            Text(
              'Product Not Found',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Return to Shop',
              onPressed: () => context.go(RoutePaths.shop),
            ),
          ],
        ),
      );
    }

    final variants = product.variants;
    final activeVariant = variants.isNotEmpty
        ? variants[_selectedVariantIndex.clamp(0, variants.length - 1)]
        : null;
    final price = activeVariant?.effectivePricePkr ?? product.effectivePricePkr;
    final regularPrice =
        activeVariant?.regularPricePkr ?? product.regularPricePkr;
    final sku = activeVariant?.sku ?? product.sku;
    final stock = activeVariant?.availableStock ?? product.totalAvailableStock;
    final discountPct = CurrencyFormatter.discountPercent(regularPrice, price);

    final galleryViews = [
      product.packSubtitle.isEmpty
          ? 'Front Presentation'
          : product.packSubtitle,
      'Inside the Box · Artisanal Finish',
      'Gifting Presentation & Nutrition',
    ];

    final reviews = store.reviews
        .where((r) => r.productId == product.id && r.isApproved)
        .toList();
    final related = store.products
        .where((p) => p.id != product.id && p.isPublished)
        .take(4)
        .toList();

    final isDesktop = Responsive.isDesktop(context);

    final galleryColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            ProductVisual(
              title: product.title,
              subtitle: galleryViews[_selectedGalleryIndex],
              accentHex: product.accentHex,
              imageUrl: product.images.isNotEmpty ? product.images.first : '',
              productType: product.productType,
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: FilledButton.tonalIcon(
                onPressed: () => _openZoomDialog(
                  context,
                  product,
                  galleryViews[_selectedGalleryIndex],
                ),
                icon: const Icon(Icons.zoom_in, size: 18),
                label: const Text('Zoom'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (var i = 0; i < galleryViews.length; i++) ...[
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedGalleryIndex = i),
                  borderRadius: AppRadii.mdRadius,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite,
                      borderRadius: AppRadii.mdRadius,
                      border: Border.all(
                        color: _selectedGalleryIndex == i
                            ? AppColors.deepBurgundy
                            : AppColors.borderLight,
                        width: _selectedGalleryIndex == i ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      galleryViews[i],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              if (i < galleryViews.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );

    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (product.badgeText.isNotEmpty)
              AppBadge(
                label: product.badgeText,
                variant: BadgeVariant.burgundy,
              ),
            if (discountPct > 0)
              AppBadge(
                label: 'Save $discountPct%',
                variant: BadgeVariant.success,
              ),
            AppBadge(
              label: stock > 0 ? 'In Stock ($stock available)' : 'Out of Stock',
              variant: stock > 0 ? BadgeVariant.gold : BadgeVariant.error,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(product.title, style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.star_rounded,
              size: 18,
              color: AppColors.artisanGold,
            ),
            const SizedBox(width: 4),
            Text(
              '${product.ratingAverage.toStringAsFixed(1)} (${product.ratingCount} reviews) · SKU: $sku',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              CurrencyFormatter.formatPkr(price),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.deepBurgundy,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (regularPrice > price)
              Text(
                CurrencyFormatter.formatPkr(regularPrice),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.subtleTaupe,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(product.description, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.lg),

        // Variant Selector
        if (variants.isNotEmpty) ...[
          Text(
            'Select Option / Box Size',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < variants.length; i++)
                ChoiceChip(
                  label: Text(
                    '${variants[i].title} · ${CurrencyFormatter.formatPkr(variants[i].effectivePricePkr)}',
                  ),
                  selected: _selectedVariantIndex == i,
                  onSelected: (_) => setState(() {
                    _selectedVariantIndex = i;
                    _quantity = 1;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Quantity & Purchase CTAs
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$_quantity',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: _quantity < stock
                        ? () => setState(() => _quantity++)
                        : null,
                  ),
                ],
              ),
            ),
            PrimaryButton(
              label:
                  'Add to Cart · ${CurrencyFormatter.formatPkr(price * _quantity)}',
              icon: Icons.shopping_bag_outlined,
              onPressed: stock > 0
                  ? () {
                      ref
                          .read(storeProvider.notifier)
                          .addProductToCart(
                            product,
                            variant: activeVariant,
                            quantity: _quantity,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product.title} added to cart.'),
                          action: SnackBarAction(
                            label: 'Cart',
                            textColor: AppColors.softSand,
                            onPressed: () => context.go(RoutePaths.cart),
                          ),
                        ),
                      );
                    }
                  : null,
            ),
            SecondaryButton(
              label: 'Buy Now',
              onPressed: stock > 0
                  ? () {
                      ref
                          .read(storeProvider.notifier)
                          .addProductToCart(
                            product,
                            variant: activeVariant,
                            quantity: _quantity,
                          );
                      context.go(RoutePaths.checkout);
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // Structured Product Information Accordions
        _DetailAccordion(
          title: 'Ingredients',
          content: product.ingredients.isEmpty
              ? 'Handcrafted fresh in Lahore with Halal-certified ingredients.'
              : product.ingredients,
          initiallyExpanded: true,
        ),
        _DetailAccordion(
          title: 'Allergens',
          content: product.allergens.isEmpty
              ? 'Processed in a kitchen that handles tree nuts, dairy, gluten, and sesame.'
              : 'Contains: ${product.allergens.join(', ')}.',
        ),
        if (product.nutritionFacts.isNotEmpty)
          _DetailAccordion(
            title: 'Nutrition Facts',
            content: product.nutritionFacts.entries
                .map((e) => '${e.key}: ${e.value}')
                .join('\n'),
          ),
        _DetailAccordion(
          title: 'Storage & Shelf Life',
          content:
              '${product.storageInfo}\n\nShelf life: ${product.shelfLife}.',
        ),
      ],
    );

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: () => context.go(RoutePaths.home),
                child: const Text('Home'),
              ),
              const Text('/'),
              InkWell(
                onTap: () => context.go(RoutePaths.shop),
                child: const Text('Shop'),
              ),
              const Text('/'),
              Text(
                product.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: galleryColumn),
                const SizedBox(width: AppSpacing.xxl),
                Expanded(flex: 6, child: infoColumn),
              ],
            )
          else ...[
            galleryColumn,
            const SizedBox(height: AppSpacing.xl),
            infoColumn,
          ],

          const SizedBox(height: AppSpacing.xxl),
          const Divider(),
          const SizedBox(height: AppSpacing.xl),

          // Customer Reviews + Write Review
          Text(
            'Customer Reviews (${reviews.length})',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final rev in reviews)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: AppRadii.mdRadius,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < rev.rating; i++)
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.artisanGold,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        rev.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(rev.comment),
                  const SizedBox(height: 4),
                  Text(
                    '${rev.authorName} · ${rev.city}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),

          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: AppRadii.lgRadius,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Write a Review',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: 240,
                      child: TextField(
                        controller: _reviewNameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Your name',
                        ),
                      ),
                    ),
                    DropdownButton<String>(
                      value: _reviewCity,
                      items: [
                        for (final c in AppConstants.pakistanCities)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _reviewCity = v);
                      },
                    ),
                    DropdownButton<int>(
                      value: _reviewRating,
                      items: [
                        for (var r = 5; r >= 1; r--)
                          DropdownMenuItem(value: r, child: Text('$r Stars')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _reviewRating = v);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _reviewTitleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Review headline',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _reviewBodyCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'Share your thoughts on freshness, taste, and packaging...',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Submit Review',
                  compact: true,
                  onPressed: () {
                    if (_reviewNameCtrl.text.trim().isEmpty ||
                        _reviewBodyCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter your name and review.'),
                        ),
                      );
                      return;
                    }
                    ref
                        .read(storeProvider.notifier)
                        .submitReview(
                          productId: product.id,
                          authorName: _reviewNameCtrl.text,
                          city: _reviewCity,
                          rating: _reviewRating,
                          title: _reviewTitleCtrl.text.isEmpty
                              ? 'Great experience'
                              : _reviewTitleCtrl.text,
                          comment: _reviewBodyCtrl.text,
                        );
                    _reviewNameCtrl.clear();
                    _reviewTitleCtrl.clear();
                    _reviewBodyCtrl.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Thank you for your review!'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),
          Text(
            'You May Also Like',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = Responsive.productGridColumns(context);
              const gap = AppSpacing.md;
              final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final rel in related)
                    SizedBox(
                      width: width,
                      child: ProductCard(product: rel),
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

class _DetailAccordion extends StatelessWidget {
  const _DetailAccordion({
    required this.title,
    required this.content,
    this.initiallyExpanded = false,
  });

  final String title;
  final String content;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        shape: const Border(),
        initiallyExpanded: initiallyExpanded,
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(content, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
