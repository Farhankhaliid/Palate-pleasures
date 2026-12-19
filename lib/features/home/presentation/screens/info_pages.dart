import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(storeProvider.select((s) => s.settings));

    return ResponsiveContainer(
      maxWidth: AppSpacing.narrowContentWidth,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBadge(label: 'OUR HERITAGE', variant: BadgeVariant.gold),
          const SizedBox(height: AppSpacing.md),
          Text(
            settings.brandStoryTitle,
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            settings.brandStoryBody,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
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
                  'Our Standards',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                const _StandardBullet(
                  '100% Halal-certified Belgian dark, milk & white chocolate.',
                ),
                const _StandardBullet(
                  'Hand-pitted Medjool & Khudri dates packed fresh in small Lahore batches.',
                ),
                const _StandardBullet(
                  'Zero artificial preservatives, palm oil, or refined white sugar in our granola & seed blends.',
                ),
                const _StandardBullet(
                  'Insulated nationwide delivery across Pakistan with dedicated gifting care.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              PrimaryButton(
                label: 'Explore Our Collection',
                onPressed: () => context.go(RoutePaths.shop),
              ),
              SecondaryButton(
                label: 'Corporate Gifting',
                onPressed: () => context.go(RoutePaths.corporate),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StandardBullet extends StatelessWidget {
  const _StandardBullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 18, color: AppColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class FaqsScreen extends ConsumerWidget {
  const FaqsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faqs = ref.watch(
      storeProvider.select((s) => s.faqs.where((f) => f.isActive).toList()),
    );

    return ResponsiveContainer(
      maxWidth: AppSpacing.narrowContentWidth,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            kicker: 'Help Center',
            title: 'Frequently Asked Questions',
            subtitle:
                'Everything you need to know about freshness, storage, delivery across Pakistan, and custom gifting.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final faq in faqs)
            Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ExpansionTile(
                shape: const Border(),
                title: Text(
                  faq.question,
                  style: Theme.of(context).textTheme.titleMedium,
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
        ],
      ),
    );
  }
}
