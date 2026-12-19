import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/core/utils/validators.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/product_model.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/product_card.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _newsletterController = TextEditingController();

  @override
  void dispose() {
    _newsletterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final isMobile = Responsive.isMobile(context);
    final published = store.products.where((p) => p.isPublished).toList();
    final bestsellers = published.where((p) => p.isBestseller).toList()
      ..sort((a, b) => a.bestsellerRank.compareTo(b.bestsellerRank));
    final dateProducts = published
        .where((p) => p.categoryId == 'cat_dates')
        .take(4)
        .toList();
    final wellnessProducts = published
        .where(
          (p) => p.categoryId == 'cat_granola' || p.categoryId == 'cat_seeds',
        )
        .take(4)
        .toList();
    final giftProducts = published
        .where((p) => p.productType == ProductType.giftBox)
        .take(4)
        .toList();
    final approvedReviews = store.reviews.where((r) => r.isApproved).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Hero Banner
        Container(
          color: AppColors.deepBurgundy,
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? AppSpacing.xl : AppSpacing.xxxl,
          ),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppBadge(
                  label: store.settings.heroKicker,
                  variant: BadgeVariant.gold,
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Text(
                    store.settings.heroTitle,
                    style:
                        (isMobile
                                ? Theme.of(context).textTheme.displayMedium
                                : Theme.of(context).textTheme.displayLarge)
                            ?.copyWith(color: AppColors.warmCream),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    store.settings.heroSubtitle,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: AppColors.warmBeige),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // New Flavour Quick Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final flv in store.flavours.where((f) => f.isNew))
                      ActionChip(
                        backgroundColor: AppColors.burgundyDark,
                        side: const BorderSide(color: Color(0x55F2E7D5)),
                        label: Text(
                          '★ ${flv.name}',
                          style: const TextStyle(
                            color: AppColors.warmCream,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () => context.go(RoutePaths.boxBuilder),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => context.go(RoutePaths.shop),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warmCream,
                        foregroundColor: AppColors.deepBurgundy,
                      ),
                      icon: const Icon(Icons.storefront_outlined, size: 18),
                      label: const Text('Shop Collection'),
                    ),
                    SecondaryButton(
                      label: 'Make Your Own Box',
                      icon: Icons.card_giftcard_outlined,
                      onDark: true,
                      onPressed: () => context.go(RoutePaths.boxBuilder),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: const [
                    _TrustItem('4.9 ★ from 500+ verified reviews'),
                    _TrustItem('100% Halal Belgian Chocolate'),
                    _TrustItem('Cash on Delivery Across Pakistan'),
                  ],
                ),
              ],
            ),
          ),
        ),

        // 2. Best-Selling Products
        Container(
          color: AppColors.warmBeige,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                SectionHeader(
                  kicker: 'Most Loved Across Pakistan',
                  title: 'Best Sellers',
                  subtitle:
                      'Hand-packed daily in Lahore — our customers’ top-rated boxes and pantry favourites.',
                  trailing: SecondaryButton(
                    label: 'Shop All',
                    compact: true,
                    onPressed: () => context.go(RoutePaths.shop),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _ResponsiveProductGrid(products: bestsellers),
              ],
            ),
          ),
        ),

        // 3. Shop by Category
        Container(
          color: AppColors.warmCream,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Browse Our Kitchen',
                  title: 'Shop by Category',
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = Responsive.isMobile(context)
                        ? 1
                        : Responsive.isTablet(context)
                        ? 2
                        : 5;
                    const gap = AppSpacing.sm;
                    final width =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final cat in store.categories.where(
                          (c) => c.isActive,
                        ))
                          SizedBox(
                            width: width,
                            child: _CategoryTile(
                              title: cat.name,
                              description: cat.description,
                              onTap: () => context.go(
                                cat.slug == 'bundles'
                                    ? RoutePaths.bundles
                                    : '${RoutePaths.shop}?category=${cat.slug}',
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 4. Featured Collections
        Container(
          color: AppColors.warmBeige,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Curated Edits',
                  title: 'Featured Collections',
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = Responsive.isMobile(context) ? 1 : 3;
                    const gap = AppSpacing.md;
                    final width =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final col in store.collections.where(
                          (c) => c.isFeatured && c.isActive,
                        ))
                          SizedBox(
                            width: width,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: AppColors.pureWhite,
                                borderRadius: AppRadii.lgRadius,
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                                boxShadow: AppShadows.subtle,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppBadge(
                                    label: col.name.toUpperCase(),
                                    variant: BadgeVariant.gold,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    col.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    col.description,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  TextButton.icon(
                                    onPressed: () => context.go(
                                      '${RoutePaths.shop}?collection=${col.slug}',
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                    ),
                                    label: const Text('View Collection'),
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
          ),
        ),

        // 5. Chocolate Dates Range Showcase
        Container(
          color: AppColors.warmCream,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                SectionHeader(
                  kicker: 'Signature Confections',
                  title: 'Chocolate-Stuffed Dates',
                  subtitle:
                      'Eight handcrafted flavours filled with Iranian pistachio kunafa, espresso mascarpone, and roasted nuts.',
                  trailing: SecondaryButton(
                    label: 'See All Dates',
                    compact: true,
                    onPressed: () =>
                        context.go('${RoutePaths.shop}?category=dates'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _ResponsiveProductGrid(products: dateProducts),
              ],
            ),
          ),
        ),

        // 6. Brand Introduction / Story
        Container(
          color: AppColors.deepBurgundy,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.xl,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 660),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppBadge(
                        label: 'OUR STORY',
                        variant: BadgeVariant.gold,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        store.settings.brandStoryTitle,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(color: AppColors.warmCream),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        store.settings.brandStoryBody,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.warmBeige,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SecondaryButton(
                        label: 'Read Our Story',
                        onDark: true,
                        onPressed: () => context.go(RoutePaths.about),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: isMobile ? double.infinity : 360,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.burgundyDark,
                    borderRadius: AppRadii.xlRadius,
                    border: Border.all(color: const Color(0x40F2E7D5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _StatRow('200+', 'Corporate Teams Served'),
                      Divider(color: Color(0x33F2E7D5), height: 24),
                      _StatRow('18,000+', 'Gift Boxes Hand-Packed'),
                      Divider(color: Color(0x33F2E7D5), height: 24),
                      _StatRow('4.9 / 5', 'Verified Customer Rating'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 7. Granola & Seed Cycling Range Showcase
        Container(
          color: AppColors.warmBeige,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                SectionHeader(
                  kicker: 'Clean Daily Nutrition',
                  title: 'Artisanal Granola & Seed Cycling',
                  subtitle:
                      'Small-batch honey & protein granola paired with freshly milled Phase 1 & Phase 2 seed cycling kits.',
                  trailing: SecondaryButton(
                    label: 'Explore Wellness',
                    compact: true,
                    onPressed: () => context.go(
                      '${RoutePaths.shop}?collection=daily-wellness',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _ResponsiveProductGrid(products: wellnessProducts),
              ],
            ),
          ),
        ),

        // 8. Gift Box Showcase & Custom Box Promotion
        Container(
          color: AppColors.warmCream,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Thoughtful Presentation',
                  title: 'Luxury Gift Boxes & Custom Box Builder',
                ),
                const SizedBox(height: AppSpacing.xl),
                if (giftProducts.isNotEmpty) ...[
                  _ResponsiveProductGrid(products: giftProducts),
                  const SizedBox(height: AppSpacing.xl),
                ],
                Container(
                  padding: EdgeInsets.all(
                    isMobile ? AppSpacing.lg : AppSpacing.xl,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite,
                    borderRadius: AppRadii.xlRadius,
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.lg,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppBadge(
                              label: 'MAKE YOUR OWN BOX',
                              variant: BadgeVariant.burgundy,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Curate 6, 12, 20, or 24 Dates Exactly Your Way',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Select box capacity, mix your favourite flavours with live pricing & allergen tracking, choose luxury ribbon packaging, and include a personal gift card.',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.mutedCocoa),
                            ),
                          ],
                        ),
                      ),
                      PrimaryButton(
                        label: 'Design Your Box',
                        icon: Icons.card_giftcard_outlined,
                        onPressed: () => context.go(RoutePaths.boxBuilder),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 9. Corporate Gifting & Wedding Favours
        Container(
          color: AppColors.deepBurgundy,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Bespoke Events & Executive Gifting',
                  title: 'Corporate Gifting & Wedding Favours',
                  onDark: true,
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = Responsive.isMobile(context) ? 1 : 2;
                    const gap = AppSpacing.lg;
                    final width =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        SizedBox(
                          width: width,
                          child: _GiftingFeatureCard(
                            badge: 'CORPORATE GIFTING · MOQ 30 BOXES',
                            title: 'Your Logo on Our Signature Boxes',
                            body:
                                'Impress clients, teams, and Ramadan/Eid partners with custom gold-foiled logo sleeves, tiered volume pricing, and nationwide multi-address dispatch.',
                            ctaLabel: 'Request Corporate Quote',
                            onTap: () => context.go(RoutePaths.corporate),
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: _GiftingFeatureCard(
                            badge: 'WEDDING & NIKAH FAVOURS · MOQ 50',
                            title: 'Bespoke Nikah, Mehndi & Walima Favours',
                            body:
                                'Custom satin ribbon pouches, keepsake mini boxes, and personalized couple name cards crafted fresh for your celebration.',
                            ctaLabel: 'Configure Wedding Favours',
                            onTap: () => context.go(RoutePaths.wedding),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 10. Customer Video Testimonials
        Container(
          color: AppColors.warmCream,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Real Unboxings, Real Moments',
                  title: 'Watch Before You Order',
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = Responsive.isMobile(context)
                        ? 1
                        : Responsive.isTablet(context)
                        ? 2
                        : 4;
                    const gap = AppSpacing.md;
                    final width =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final vid in store.videoTestimonials)
                          SizedBox(
                            width: width,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: Color(vid.accentHex),
                                borderRadius: AppRadii.lgRadius,
                                boxShadow: AppShadows.card,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      AppBadge(
                                        label: vid.durationLabel,
                                        variant: BadgeVariant.gold,
                                        icon: Icons.play_arrow_rounded,
                                      ),
                                      Text(
                                        vid.city,
                                        style: const TextStyle(
                                          color: AppColors.warmBeige,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    '"${vid.quote}"',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: AppColors.warmCream),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    '— ${vid.authorName}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: AppColors.softSand),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  SecondaryButton(
                                    label: vid.ctaLabel,
                                    compact: true,
                                    onDark: true,
                                    fullWidth: true,
                                    onPressed: () => context.go(vid.ctaRoute),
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
          ),
        ),

        // 11. Customer Reviews
        Container(
          color: AppColors.warmBeige,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Verified Feedback',
                  title: 'What Our Customers Say',
                ),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = Responsive.isMobile(context) ? 1 : 2;
                    const gap = AppSpacing.md;
                    final width =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final rev in approvedReviews.take(4))
                          SizedBox(
                            width: width,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: AppColors.pureWhite,
                                borderRadius: AppRadii.lgRadius,
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      for (var i = 0; i < rev.rating; i++)
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 16,
                                          color: AppColors.artisanGold,
                                        ),
                                      const Spacer(),
                                      const AppBadge(
                                        label: 'Verified Buyer',
                                        variant: BadgeVariant.success,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    rev.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    rev.comment,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    '${rev.authorName} · ${rev.city}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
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
          ),
        ),

        // 12. FAQs
        Container(
          color: AppColors.warmCream,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            maxWidth: AppSpacing.narrowContentWidth,
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Good to Know',
                  title: 'Frequently Asked Questions',
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final faq in store.faqs.where((f) => f.isActive).take(5))
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      shape: const Border(),
                      title: Text(
                        faq.question,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            faq.answer,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                TextButton.icon(
                  onPressed: () => context.go(RoutePaths.faqs),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('See All FAQs'),
                ),
              ],
            ),
          ),
        ),

        // 13. Newsletter Subscription
        Container(
          color: AppColors.warmBeige,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: ResponsiveContainer(
            maxWidth: 680,
            child: Column(
              children: [
                const SectionHeader(
                  kicker: 'Join the Table',
                  title: 'Get 10% Off Your First Box',
                  subtitle:
                      'Subscribe for seasonal limited-edition flavours, Eid pre-orders, and subscriber-only gift offers.',
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    SizedBox(
                      width: isMobile ? double.infinity : 360,
                      child: TextField(
                        controller: _newsletterController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'Enter your email address',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                    ),
                    PrimaryButton(
                      label: 'Subscribe',
                      onPressed: () {
                        final email = _newsletterController.text.trim();
                        final err = Validators.email(email);
                        if (err != null) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        ref
                            .read(storeProvider.notifier)
                            .subscribeNewsletter(email);
                        _newsletterController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Welcome to Nakhla & Co.! Use code WELCOME10 at checkout.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResponsiveProductGrid extends StatelessWidget {
  const _ResponsiveProductGrid({required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = Responsive.productGridColumns(context);
        const gap = AppSpacing.md;
        final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final product in products)
              SizedBox(
                width: width,
                child: ProductCard(product: product),
              ),
          ],
        );
      },
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.verified_outlined,
          size: 15,
          color: AppColors.softSand,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.warmBeige,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pureWhite,
      borderRadius: AppRadii.lgRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.lgRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadii.lgRadius,
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppShadows.subtle,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Row(
                children: [
                  Text(
                    'Explore',
                    style: TextStyle(
                      color: AppColors.deepBurgundy,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward,
                    size: 14,
                    color: AppColors.deepBurgundy,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineLarge?.copyWith(color: AppColors.softSand),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.warmCream),
          ),
        ),
      ],
    );
  }
}

class _GiftingFeatureCard extends StatelessWidget {
  const _GiftingFeatureCard({
    required this.badge,
    required this.title,
    required this.body,
    required this.ctaLabel,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String body;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.burgundyDark,
        borderRadius: AppRadii.xlRadius,
        border: Border.all(color: const Color(0x40F2E7D5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppBadge(label: badge, variant: BadgeVariant.gold),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: AppColors.warmCream),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.warmBeige),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warmCream,
              foregroundColor: AppColors.deepBurgundy,
            ),
            child: Text(ctaLabel),
          ),
        ],
      ),
    );
  }
}
