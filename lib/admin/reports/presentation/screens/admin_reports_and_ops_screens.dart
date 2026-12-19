import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/cms_and_ops_models.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';

class AdminAnalyticsReportsScreen extends ConsumerWidget {
  const AdminAnalyticsReportsScreen({super.key});

  String _buildCsv(StoreState store) {
    final buf = StringBuffer()
      ..writeln(
        'OrderNumber,Customer,City,PaymentMethod,Status,SubtotalPKR,DiscountPKR,DeliveryPKR,TotalPKR,EstCogsPKR',
      );
    for (final o in store.orders) {
      buf.writeln(
        '${o.orderNumber},"${o.customerName}",${o.city},${o.paymentMethod.name},${o.orderStatus.name},${o.subtotalPkr},${o.discountPkr + o.prepaidDiscountPkr},${o.deliveryFeePkr},${o.totalPkr},${o.estimatedCogsPkr}',
      );
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    final validOrders = store.orders
        .where(
          (o) =>
              o.orderStatus != OrderStatus.cancelled &&
              o.orderStatus != OrderStatus.refunded,
        )
        .toList();
    final refundedOrders = store.orders
        .where((o) => o.orderStatus == OrderStatus.refunded)
        .toList();

    final grossRevenue = validOrders.fold(0, (s, o) => s + o.totalPkr);
    final totalRefunds = refundedOrders.fold(0, (s, o) => s + o.totalPkr);
    final cogs = validOrders.fold(0, (s, o) => s + o.estimatedCogsPkr);
    final courierCosts = validOrders.fold(0, (s, o) => s + o.courierCostPkr);
    final operatingExpenses = store.expenses.fold(0, (s, e) => s + e.amountPkr);
    final grossProfit = grossRevenue - cogs - courierCosts;
    final estimatedNetProfit = grossProfit - operatingExpenses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Financial Reports & P&L Analytics',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  'Clearly separates gross revenue from COGS, courier costs, operating expenses, and estimated net profit.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            PrimaryButton(
              label: 'Export CSV',
              icon: Icons.download_outlined,
              compact: true,
              onPressed: () {
                final csv = _buildCsv(store);
                Clipboard.setData(ClipboardData(text: csv));
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Financial Report CSV (Copied)'),
                    content: SizedBox(
                      width: 560,
                      child: SingleChildScrollView(
                        child: SelectableText(
                          csv,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      PrimaryButton(
                        label: 'Done',
                        compact: true,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            _FinanceTile('Gross Revenue', grossRevenue, AppColors.deepBurgundy),
            _FinanceTile('Estimated COGS', cogs, AppColors.chocolateBrown),
            _FinanceTile('Courier Costs', courierCosts, AppColors.warning),
            _FinanceTile(
              'Operating Expenses',
              operatingExpenses,
              AppColors.error,
            ),
            _FinanceTile('Refunds', totalRefunds, AppColors.mutedCocoa),
            _FinanceTile('Gross Profit', grossProfit, AppColors.success),
            _FinanceTile(
              'Est. Net Profit',
              estimatedNetProfit,
              estimatedNetProfit >= 0 ? AppColors.success : AppColors.error,
            ),
          ],
        ),
      ],
    );
  }
}

class _FinanceTile extends StatelessWidget {
  const _FinanceTile(this.label, this.amountPkr, this.color);
  final String label;
  final int amountPkr;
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.formatPkr(amountPkr),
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

class AdminExpensesAndBatchesScreen extends ConsumerWidget {
  const AdminExpensesAndBatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Expenses (${store.expenses.length})',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            PrimaryButton(
              label: 'Log Expense',
              icon: Icons.add,
              compact: true,
              onPressed: () {
                final titleCtrl = TextEditingController();
                final amtCtrl = TextEditingController();
                var cat = 'Ingredients';
                showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Record Operating Expense'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: cat,
                          items: const [
                            DropdownMenuItem(
                              value: 'Ingredients',
                              child: Text('Ingredients'),
                            ),
                            DropdownMenuItem(
                              value: 'Packaging',
                              child: Text('Packaging'),
                            ),
                            DropdownMenuItem(
                              value: 'Courier',
                              child: Text('Courier'),
                            ),
                            DropdownMenuItem(
                              value: 'Marketing',
                              child: Text('Marketing'),
                            ),
                            DropdownMenuItem(
                              value: 'Operations',
                              child: Text('Operations'),
                            ),
                          ],
                          onChanged: (v) => cat = v ?? 'Ingredients',
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: amtCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Amount (PKR)',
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
                          final amt = int.tryParse(amtCtrl.text.trim()) ?? 0;
                          if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                          ref
                              .read(storeProvider.notifier)
                              .addExpense(
                                ExpenseModel(
                                  id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
                                  category: cat,
                                  title: titleCtrl.text.trim(),
                                  amountPkr: amt,
                                  date: DateTime.now(),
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
        for (final exp in store.expenses)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(exp.title),
              subtitle: Text('${exp.category} · ${exp.notes}'),
              trailing: Text(
                CurrencyFormatter.formatPkr(exp.amountPkr),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Production Batches (${store.productionBatches.length})',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final b in store.productionBatches)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${b.batchCode} · ${b.productTitle}'),
              subtitle: Text(
                'Qty: ${b.quantityProduced} · Ingredients: ${CurrencyFormatter.formatPkr(b.ingredientCostPkr)} · Packaging: ${CurrencyFormatter.formatPkr(b.packagingCostPkr)} · Labor: ${CurrencyFormatter.formatPkr(b.laborCostPkr)}',
              ),
              trailing: Text(
                'Total ${CurrencyFormatter.formatPkr(b.totalCostPkr)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
      ],
    );
  }
}
