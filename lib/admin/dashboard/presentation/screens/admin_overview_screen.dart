import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';

enum _DateRange { all, today, last7, last30 }

class AdminOverviewScreen extends ConsumerStatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  ConsumerState<AdminOverviewScreen> createState() =>
      _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends ConsumerState<AdminOverviewScreen> {
  _DateRange _range = _DateRange.all;

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final now = DateTime.now();

    final orders = store.orders.where((o) {
      return switch (_range) {
        _DateRange.all => true,
        _DateRange.today =>
          o.createdAt.year == now.year &&
              o.createdAt.month == now.month &&
              o.createdAt.day == now.day,
        _DateRange.last7 => now.difference(o.createdAt).inDays <= 7,
        _DateRange.last30 => now.difference(o.createdAt).inDays <= 30,
      };
    }).toList();

    final nonCancelled = orders
        .where(
          (o) =>
              o.orderStatus != OrderStatus.cancelled &&
              o.orderStatus != OrderStatus.refunded,
        )
        .toList();
    final totalRevenue = nonCancelled.fold(0, (sum, o) => sum + o.totalPkr);
    final pendingOrders = orders
        .where((o) => o.orderStatus == OrderStatus.pending)
        .length;
    final completedOrders = orders
        .where(
          (o) =>
              o.orderStatus == OrderStatus.delivered ||
              o.orderStatus == OrderStatus.completed,
        )
        .length;
    final cancelledOrders = orders
        .where((o) => o.orderStatus == OrderStatus.cancelled)
        .length;
    final uniqueCustomers = orders
        .map((o) => o.email.toLowerCase())
        .toSet()
        .length;
    final aov = nonCancelled.isEmpty
        ? 0
        : (totalRevenue / nonCancelled.length).round();

    final lowStockVariants = [
      for (final p in store.products)
        for (final v in p.variants)
          if (v.isLowStock) (p, v),
    ];

    final topProducts = List.of(store.products)
      ..sort(
        (a, b) => b.variants
            .fold(0, (s, v) => s + v.soldQuantity)
            .compareTo(a.variants.fold(0, (s, v) => s + v.soldQuantity)),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header + Date Filters
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Text(
              'Nakhla & Co. Operations Console',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SegmentedButton<_DateRange>(
              segments: const [
                ButtonSegment(value: _DateRange.all, label: Text('All')),
                ButtonSegment(value: _DateRange.today, label: Text('Today')),
                ButtonSegment(value: _DateRange.last7, label: Text('7 Days')),
                ButtonSegment(value: _DateRange.last30, label: Text('30 Days')),
              ],
              selected: {_range},
              onSelectionChanged: (s) => setState(() => _range = s.first),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // KPI Cards
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            _KpiCard(
              'Total Revenue',
              CurrencyFormatter.formatPkr(totalRevenue),
              Icons.payments_outlined,
              AppColors.deepBurgundy,
            ),
            _KpiCard(
              'Total Orders',
              '${orders.length}',
              Icons.receipt_long_outlined,
              AppColors.chocolateBrown,
            ),
            _KpiCard(
              'Pending Orders',
              '$pendingOrders',
              Icons.hourglass_top_outlined,
              AppColors.warning,
            ),
            _KpiCard(
              'Completed / Cancelled',
              '$completedOrders / $cancelledOrders',
              Icons.check_circle_outline,
              AppColors.success,
            ),
            _KpiCard(
              'Unique Customers',
              '$uniqueCustomers',
              Icons.people_outline,
              AppColors.info,
            ),
            _KpiCard(
              'Avg. Order Value',
              CurrencyFormatter.formatPkr(aov),
              Icons.trending_up,
              AppColors.artisanGold,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // Two-Column Operational Panels
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            // Recent Orders
            SizedBox(
              width: 560,
              child: _AdminPanel(
                title: 'Recent Orders',
                actionLabel: 'Manage All',
                onAction: () => context.go(RoutePaths.adminOrders),
                child: Column(
                  children: [
                    for (final o in orders.take(5))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${o.orderNumber} · ${o.customerName}'),
                        subtitle: Text(
                          '${o.city} · ${o.paymentMethod.label} · ${o.items.length} item(s)',
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.formatPkr(o.totalPkr),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            AppBadge(
                              label: o.orderStatus.label,
                              variant: o.orderStatus == OrderStatus.delivered
                                  ? BadgeVariant.success
                                  : BadgeVariant.gold,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Low Stock Alerts
            SizedBox(
              width: 440,
              child: _AdminPanel(
                title: 'Low-Stock Alerts (${lowStockVariants.length})',
                actionLabel: 'Inventory',
                onAction: () => context.go(RoutePaths.adminInventory),
                child: lowStockVariants.isEmpty
                    ? const Text('All variants are well stocked.')
                    : Column(
                        children: [
                          for (final (p, v) in lowStockVariants)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(p.title),
                              subtitle: Text('${v.title} · SKU ${v.sku}'),
                              trailing: AppBadge(
                                label: '${v.availableStock} left',
                                variant: BadgeVariant.error,
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Top-Selling Products Visual Bar Chart
        _AdminPanel(
          title: 'Top-Selling Products (Units Sold)',
          actionLabel: 'Analytics',
          onAction: () => context.go(RoutePaths.adminAnalytics),
          child: Column(
            children: [
              for (final p in topProducts.take(5)) ...[
                Builder(
                  builder: (context) {
                    final sold = p.variants.fold(
                      0,
                      (s, v) => s + v.soldQuantity,
                    );
                    final maxSold = topProducts.first.variants
                        .fold(0, (s, v) => s + v.soldQuantity)
                        .clamp(1, 999999);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 240,
                            child: Text(
                              p.title,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: (sold / maxSold).clamp(0.05, 1.0),
                              minHeight: 10,
                              borderRadius: AppRadii.pillRadius,
                              backgroundColor: AppColors.warmBeige,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.deepBurgundy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 72,
                            child: Text(
                              '$sold sold',
                              textAlign: TextAlign.right,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminPanel extends StatelessWidget {
  const _AdminPanel({
    required this.title,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ),
            const Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}
