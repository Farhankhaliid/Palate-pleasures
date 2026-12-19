import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class TrackOrderScreen extends ConsumerStatefulWidget {
  const TrackOrderScreen({super.key, this.initialOrderNumber});

  final String? initialOrderNumber;

  @override
  ConsumerState<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends ConsumerState<TrackOrderScreen> {
  late final TextEditingController _orderCtrl;
  String _searchNumber = '';

  @override
  void initState() {
    super.initState();
    _searchNumber = widget.initialOrderNumber ?? '';
    _orderCtrl = TextEditingController(text: _searchNumber);
  }

  @override
  void dispose() {
    _orderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(storeProvider.select((s) => s.orders));
    final matched = _searchNumber.trim().isEmpty
        ? null
        : orders
              .where(
                (o) =>
                    o.orderNumber.toLowerCase() ==
                    _searchNumber.trim().toLowerCase(),
              )
              .firstOrNull;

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
            kicker: 'Live Dispatch Updates',
            title: 'Track Your Order',
            subtitle:
                'Enter your Nakhla & Co. order ID (e.g. NK-20261218-1001) to view production and courier status.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _orderCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter Order ID (e.g. NK-20261218-1001)',
                    prefixIcon: Icon(Icons.local_shipping_outlined),
                  ),
                  onSubmitted: (v) => setState(() => _searchNumber = v),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              PrimaryButton(
                label: 'Track',
                onPressed: () =>
                    setState(() => _searchNumber = _orderCtrl.text),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_searchNumber.isNotEmpty && matched == null)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.errorTint,
                borderRadius: AppRadii.lgRadius,
              ),
              child: Text(
                'No order found matching "$_searchNumber". Please double-check your order ID.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
              ),
            )
          else if (matched != null)
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: AppRadii.xlRadius,
                border: Border.all(color: AppColors.borderLight),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      Text(
                        matched.orderNumber,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      AppBadge(
                        label: matched.orderStatus.label.toUpperCase(),
                        variant: BadgeVariant.burgundy,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Recipient: ${matched.customerName} · ${matched.city} · Total: ${CurrencyFormatter.formatPkr(matched.totalPkr)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (matched.courier.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Courier: ${matched.courier} · Tracking #: ${matched.trackingNumber}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.deepBurgundy,
                      ),
                    ),
                  ],
                  const Divider(height: 28),
                  Text(
                    'Status Timeline',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final entry in matched.statusHistory.reversed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 18,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.status.label,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                if (entry.note.isNotEmpty)
                                  Text(
                                    entry.note,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                Text(
                                  DateFormat(
                                    'dd MMM yyyy · hh:mm a',
                                  ).format(entry.timestamp),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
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
