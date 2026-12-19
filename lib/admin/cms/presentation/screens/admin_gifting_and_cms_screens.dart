import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/cms_and_ops_models.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';

class AdminCorporateEnquiriesScreen extends ConsumerWidget {
  const AdminCorporateEnquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enquiries = ref.watch(
      storeProvider.select((s) => s.corporateEnquiries),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Corporate Gifting Enquiries (${enquiries.length})',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final enq in enquiries)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(
                        '${enq.companyName} (${enq.id})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      AppBadge(
                        label: enq.status.label,
                        variant: BadgeVariant.burgundy,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Contact: ${enq.contactPerson} · ${enq.phone} · ${enq.email}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    '${enq.quantity} × ${enq.boxType} · Est. Budget: ${CurrencyFormatter.formatPkr(enq.budgetPkr)} · City: ${enq.deliveryCity} · Needed: ${enq.requiredDate}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<EnquiryStatus>(
                    value: enq.status,
                    items: [
                      for (final s in EnquiryStatus.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref
                            .read(storeProvider.notifier)
                            .updateCorporateEnquiry(enq.id, status: v);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class AdminWeddingEnquiriesScreen extends ConsumerWidget {
  const AdminWeddingEnquiriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enquiries = ref.watch(
      storeProvider.select((s) => s.weddingEnquiries),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Wedding Favours Enquiries (${enquiries.length})',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final enq in enquiries)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    children: [
                      Text(
                        '${enq.customerName} — ${enq.eventType} (${enq.id})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      AppBadge(
                        label: enq.status.label,
                        variant: BadgeVariant.gold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${enq.quantity} × ${enq.packaging} (${enq.theme}) · Budget: ${CurrencyFormatter.formatPkr(enq.budgetPkr)} · ${enq.deliveryCity} · Event: ${enq.eventDate}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (enq.customMessage.isNotEmpty)
                    Text('Card note: "${enq.customMessage}"'),
                  const SizedBox(height: 8),
                  DropdownButton<EnquiryStatus>(
                    value: enq.status,
                    items: [
                      for (final s in EnquiryStatus.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref
                            .read(storeProvider.notifier)
                            .updateWeddingEnquiry(enq.id, status: v);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class AdminCouponsScreen extends ConsumerWidget {
  const AdminCouponsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coupons = ref.watch(storeProvider.select((s) => s.coupons));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Coupons & Promotions (${coupons.length})',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            PrimaryButton(
              label: 'New Coupon',
              icon: Icons.add,
              compact: true,
              onPressed: () {
                final codeCtrl = TextEditingController();
                final valCtrl = TextEditingController(text: '15');
                final minCtrl = TextEditingController(text: '2000');
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Create Coupon'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: codeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Code (e.g. EID15)',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: valCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Discount %',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: minCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min Order (PKR)',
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
                        label: 'Save',
                        compact: true,
                        onPressed: () {
                          final code = codeCtrl.text.trim().toUpperCase();
                          if (code.isEmpty) return;
                          ref
                              .read(storeProvider.notifier)
                              .addCoupon(
                                CouponModel(
                                  code: code,
                                  type: CouponType.percentage,
                                  value: int.tryParse(valCtrl.text) ?? 10,
                                  minOrderPkr: int.tryParse(minCtrl.text) ?? 0,
                                  description: 'Custom admin promotion',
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
        for (final c in coupons)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(c.code),
              subtitle: Text(
                '${c.type == CouponType.percentage ? '${c.value}% off' : CurrencyFormatter.formatPkr(c.value)} · Min order ${CurrencyFormatter.formatPkr(c.minOrderPkr)} · ${c.description}',
              ),
              trailing: AppBadge(
                label: c.isActive ? 'Active' : 'Inactive',
                variant: BadgeVariant.success,
              ),
            ),
          ),
      ],
    );
  }
}

class AdminReviewsScreen extends ConsumerWidget {
  const AdminReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(storeProvider.select((s) => s.reviews));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Reviews Moderation (${reviews.length})',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final r in reviews)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: SwitchListTile(
              title: Text('${r.title} (${r.rating}★) — ${r.authorName}'),
              subtitle: Text(r.comment),
              value: r.isApproved,
              onChanged: (_) =>
                  ref.read(storeProvider.notifier).toggleReviewApproval(r.id),
            ),
          ),
      ],
    );
  }
}

class AdminCmsScreen extends ConsumerStatefulWidget {
  const AdminCmsScreen({super.key});

  @override
  ConsumerState<AdminCmsScreen> createState() => _AdminCmsScreenState();
}

class _AdminCmsScreenState extends ConsumerState<AdminCmsScreen> {
  late final TextEditingController _announceCtrl;
  late final TextEditingController _heroTitleCtrl;
  late final TextEditingController _heroSubCtrl;
  late final TextEditingController _storyCtrl;

  @override
  void initState() {
    super.initState();
    final s = ref.read(storeProvider).settings;
    _announceCtrl = TextEditingController(text: s.announcementText);
    _heroTitleCtrl = TextEditingController(text: s.heroTitle);
    _heroSubCtrl = TextEditingController(text: s.heroSubtitle);
    _storyCtrl = TextEditingController(text: s.brandStoryBody);
  }

  @override
  void dispose() {
    _announceCtrl.dispose();
    _heroTitleCtrl.dispose();
    _heroSubCtrl.dispose();
    _storyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Homepage CMS Editor',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          const Text(
            'Updates published here immediately update the live customer storefront.',
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _announceCtrl,
            decoration: const InputDecoration(
              labelText: 'Announcement Bar Copy',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _heroTitleCtrl,
            decoration: const InputDecoration(labelText: 'Hero Headline'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _heroSubCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Hero Subtitle'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _storyCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Brand Story'),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Publish Homepage Changes',
            onPressed: () {
              final current = ref.read(storeProvider).settings;
              ref
                  .read(storeProvider.notifier)
                  .updateSettings(
                    current.copyWith(
                      announcementText: _announceCtrl.text.trim(),
                      heroTitle: _heroTitleCtrl.text.trim(),
                      heroSubtitle: _heroSubCtrl.text.trim(),
                      brandStoryBody: _storyCtrl.text.trim(),
                    ),
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Homepage CMS updated and published!'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({super.key, this.section = 'settings'});

  final String section; // 'settings' | 'shipping' | 'media' | 'staff'

  @override
  ConsumerState<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen> {
  late final TextEditingController _deliveryCtrl;
  late final TextEditingController _freeThreshCtrl;
  late final TextEditingController _bankCtrl;
  late final TextEditingController _whatsappCtrl;

  @override
  void initState() {
    super.initState();
    final s = ref.read(storeProvider).settings;
    _deliveryCtrl = TextEditingController(text: '${s.deliveryFeeStandardPkr}');
    _freeThreshCtrl = TextEditingController(
      text: '${s.freeDeliveryThresholdPkr}',
    );
    _bankCtrl = TextEditingController(text: s.bankAccountDetails);
    _whatsappCtrl = TextEditingController(text: s.whatsappNumber);
  }

  @override
  void dispose() {
    _deliveryCtrl.dispose();
    _freeThreshCtrl.dispose();
    _bankCtrl.dispose();
    _whatsappCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (widget.section) {
            'shipping' => 'Shipping Zones & Courier Fees',
            'media' => 'Media Library & Firebase Storage',
            'staff' => 'Staff Roles & Access Control',
            _ => 'Business Settings & Firebase Bootstrap',
          }, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          if (widget.section == 'staff') ...[
            const ListTile(
              title: Text('Admin Role'),
              subtitle: Text(
                'Full access to products, orders, payments, staff, settings, and audit logs.',
              ),
              trailing: AppBadge(
                label: 'ADMIN',
                variant: BadgeVariant.burgundy,
              ),
            ),
            const ListTile(
              title: Text('Manager Role'),
              subtitle: Text(
                'Orders, inventory, products, enquiries, and financial reports.',
              ),
              trailing: AppBadge(label: 'MANAGER', variant: BadgeVariant.gold),
            ),
            const ListTile(
              title: Text('Staff Role'),
              subtitle: Text(
                'Order fulfillment, kitchen batches, and shipping updates.',
              ),
              trailing: AppBadge(label: 'STAFF', variant: BadgeVariant.neutral),
            ),
          ] else if (widget.section == 'media') ...[
            const Text(
              'Firebase Storage rules enforce 5 MB max image uploads under public/products/, public/categories/, public/cms/, and receipts/. Connect Firebase via `flutterfire configure` to upload live photography directly from this panel.',
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _deliveryCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Standard Delivery Fee (PKR)',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _freeThreshCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Free Delivery Threshold (PKR)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _whatsappCtrl,
              decoration: const InputDecoration(labelText: 'WhatsApp Number'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bankCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Bank Transfer IBAN & Account Details',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                PrimaryButton(
                  label: 'Save Settings',
                  onPressed: () {
                    final cur = ref.read(storeProvider).settings;
                    ref
                        .read(storeProvider.notifier)
                        .updateSettings(
                          cur.copyWith(
                            deliveryFeeStandardPkr:
                                int.tryParse(_deliveryCtrl.text) ??
                                cur.deliveryFeeStandardPkr,
                            freeDeliveryThresholdPkr:
                                int.tryParse(_freeThreshCtrl.text) ??
                                cur.freeDeliveryThresholdPkr,
                            whatsappNumber: _whatsappCtrl.text.trim(),
                            bankAccountDetails: _bankCtrl.text.trim(),
                          ),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Business settings saved.')),
                    );
                  },
                ),
                SecondaryButton(
                  label: 'Seed Firestore Catalog',
                  icon: Icons.cloud_upload_outlined,
                  onPressed: () async {
                    try {
                      final count = await ref
                          .read(storeProvider.notifier)
                          .seedFirestore();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Seeded $count documents to Cloud Firestore!',
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
