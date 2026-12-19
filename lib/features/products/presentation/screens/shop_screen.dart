import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/product_card.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

enum _ShopSort {
  featured('Featured'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  topRated('Top Rated');

  const _ShopSort(this.label);
  final String label;
}

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({
    super.key,
    this.initialCategory,
    this.initialCollection,
    this.initialQuery,
    this.initialBestseller = false,
  });

  final String? initialCategory;
  final String? initialCollection;
  final String? initialQuery;
  final bool initialBestseller;

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  late final TextEditingController _searchController;
  String? _selectedCategorySlug;
  String? _selectedCollectionSlug;
  bool _onlyBestsellers = false;
  bool _onlyFeatured = false;
  bool _onlyInStock = false;
  double _maxPricePkr = 6000;
  _ShopSort _sort = _ShopSort.featured;
  int _page = 1;
  static const int _pageSize = 8;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _selectedCategorySlug = widget.initialCategory;
    _selectedCollectionSlug = widget.initialCollection;
    _onlyBestsellers = widget.initialBestseller;
  }

  @override
  void didUpdateWidget(covariant ShopScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory ||
        oldWidget.initialCollection != widget.initialCollection ||
        oldWidget.initialQuery != widget.initialQuery ||
        oldWidget.initialBestseller != widget.initialBestseller) {
      setState(() {
        _selectedCategorySlug = widget.initialCategory;
        _selectedCollectionSlug = widget.initialCollection;
        _onlyBestsellers = widget.initialBestseller;
        if (widget.initialQuery != null) {
          _searchController.text = widget.initialQuery!;
        }
        _page = 1;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final query = _searchController.text.trim().toLowerCase();

    final selectedCatId = _selectedCategorySlug == null
        ? null
        : store.categories
              .where((c) => c.slug == _selectedCategorySlug)
              .map((c) => c.id)
              .firstOrNull;
    final selectedColId = _selectedCollectionSlug == null
        ? null
        : store.collections
              .where((c) => c.slug == _selectedCollectionSlug)
              .map((c) => c.id)
              .firstOrNull;

    var filtered = store.products.where((p) {
      if (!p.isPublished) return false;
      if (selectedCatId != null && p.categoryId != selectedCatId) return false;
      if (selectedColId != null && !p.collectionIds.contains(selectedColId)) {
        return false;
      }
      if (_onlyBestsellers && !p.isBestseller) return false;
      if (_onlyFeatured && !p.isFeatured) return false;
      if (_onlyInStock && !p.inStock) return false;
      if (p.effectivePricePkr > _maxPricePkr) return false;
      if (query.isNotEmpty) {
        final haystack =
            '${p.title} ${p.shortDescription} ${p.ingredients} ${p.sku}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _ShopSort.featured:
        filtered.sort((a, b) => a.bestsellerRank.compareTo(b.bestsellerRank));
      case _ShopSort.priceLowHigh:
        filtered.sort(
          (a, b) => a.effectivePricePkr.compareTo(b.effectivePricePkr),
        );
      case _ShopSort.priceHighLow:
        filtered.sort(
          (a, b) => b.effectivePricePkr.compareTo(a.effectivePricePkr),
        );
      case _ShopSort.topRated:
        filtered.sort((a, b) => b.ratingAverage.compareTo(a.ratingAverage));
    }

    final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 999);
    final safePage = _page.clamp(1, totalPages);
    final pageItems = filtered
        .skip((safePage - 1) * _pageSize)
        .take(_pageSize)
        .toList();

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            kicker: 'Nakhla & Co. Catalog',
            title: 'Shop All Confections',
            subtitle:
                'Showing ${filtered.length} handcrafted products · Free delivery above Rs. 5,000.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Filter & Sort Toolbar
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: AppRadii.lgRadius,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() => _page = 1),
                        decoration: const InputDecoration(
                          hintText: 'Search products or flavours...',
                          prefixIcon: Icon(Icons.search, size: 19),
                          isDense: true,
                        ),
                      ),
                    ),
                    DropdownButton<_ShopSort>(
                      value: _sort,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final s in _ShopSort.values)
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _sort = v);
                      },
                    ),
                    SizedBox(
                      width: 240,
                      child: Row(
                        children: [
                          Text(
                            'Max: ${CurrencyFormatter.formatPkr(_maxPricePkr.round())}',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Expanded(
                            child: Slider(
                              min: 1000,
                              max: 6000,
                              divisions: 10,
                              value: _maxPricePkr,
                              onChanged: (v) => setState(() {
                                _maxPricePkr = v;
                                _page = 1;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All Categories'),
                      selected: _selectedCategorySlug == null,
                      onSelected: (_) => setState(() {
                        _selectedCategorySlug = null;
                        _page = 1;
                      }),
                    ),
                    for (final cat in store.categories.where((c) => c.isActive))
                      ChoiceChip(
                        label: Text(cat.name),
                        selected: _selectedCategorySlug == cat.slug,
                        onSelected: (_) => setState(() {
                          _selectedCategorySlug = cat.slug;
                          _page = 1;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('Bestsellers'),
                      selected: _onlyBestsellers,
                      onSelected: (v) => setState(() {
                        _onlyBestsellers = v;
                        _page = 1;
                      }),
                    ),
                    FilterChip(
                      label: const Text('Featured'),
                      selected: _onlyFeatured,
                      onSelected: (v) => setState(() {
                        _onlyFeatured = v;
                        _page = 1;
                      }),
                    ),
                    FilterChip(
                      label: const Text('In Stock Only'),
                      selected: _onlyInStock,
                      onSelected: (v) => setState(() {
                        _onlyInStock = v;
                        _page = 1;
                      }),
                    ),
                    if (_selectedCategorySlug != null ||
                        _selectedCollectionSlug != null ||
                        _onlyBestsellers ||
                        _onlyFeatured ||
                        _onlyInStock ||
                        query.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() {
                          _selectedCategorySlug = null;
                          _selectedCollectionSlug = null;
                          _onlyBestsellers = false;
                          _onlyFeatured = false;
                          _onlyInStock = false;
                          _maxPricePkr = 6000;
                          _searchController.clear();
                          _page = 1;
                        }),
                        child: const Text('Clear Filters'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Product Grid
          if (pageItems.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Column(
                  children: [
                    const Icon(Icons.search_off_outlined, size: 48),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'No products matched your filters.',
                      style: Theme.of(context).textTheme.titleLarge,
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
                    for (final p in pageItems)
                      SizedBox(
                        width: width,
                        child: ProductCard(product: p),
                      ),
                  ],
                );
              },
            ),

          // Pagination
          if (totalPages > 1) ...[
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: safePage > 1
                      ? () => setState(() => _page = safePage - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('Page $safePage of $totalPages'),
                IconButton(
                  onPressed: safePage < totalPages
                      ? () => setState(() => _page = safePage + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
