import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  final _searchCtrl = TextEditingController();
  OrderStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showInvoiceDialog(BuildContext context, OrderModel order) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Invoice · ${order.orderNumber}'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer: ${order.customerName} (${order.phone})'),
                Text('Address: ${order.address}, ${order.area}, ${order.city}'),
                Text(
                  'Payment: ${order.paymentMethod.label} (${order.paymentStatus.label})',
                ),
                const Divider(height: 20),
                for (final item in order.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${item.title} × ${item.quantity}'),
                        ),
                        Text(CurrencyFormatter.formatPkr(item.lineTotalPkr)),
                      ],
                    ),
                  ),
                const Divider(height: 20),
                Text(
                  'Subtotal: ${CurrencyFormatter.formatPkr(order.subtotalPkr)}',
                ),
                if (order.discountPkr > 0)
                  Text(
                    'Coupon Discount: -${CurrencyFormatter.formatPkr(order.discountPkr)}',
                  ),
                if (order.prepaidDiscountPkr > 0)
                  Text(
                    'Prepaid Bonus: -${CurrencyFormatter.formatPkr(order.prepaidDiscountPkr)}',
                  ),
                Text(
                  'Delivery: ${CurrencyFormatter.formatPkr(order.deliveryFeePkr)}',
                ),
                const SizedBox(height: 6),
                Text(
                  'Total: ${CurrencyFormatter.formatPkr(order.totalPkr)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
        actions: [
          PrimaryButton(
            label: 'Close',
            compact: true,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  void _openManageOrderDialog(BuildContext context, OrderModel order) {
    var status = order.orderStatus;
    var payStatus = order.paymentStatus;
    final courierCtrl = TextEditingController(text: order.courier);
    final trackingCtrl = TextEditingController(text: order.trackingNumber);
    final noteCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Manage ${order.orderNumber}'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<OrderStatus>(
                    initialValue: status,
                    decoration: const InputDecoration(
                      labelText: 'Order Status',
                    ),
                    items: [
                      for (final s in OrderStatus.values)
                        DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => status = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<PaymentStatus>(
                    initialValue: payStatus,
                    decoration: const InputDecoration(
                      labelText: 'Payment Verification',
                    ),
                    items: [
                      for (final p in PaymentStatus.values)
                        DropdownMenuItem(value: p, child: Text(p.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) setDialogState(() => payStatus = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: courierCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Courier (TCS, PostEx, Leopards, Rider)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: trackingCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tracking Number',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Status History Note (Optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Save Update',
              compact: true,
              onPressed: () {
                ref
                    .read(storeProvider.notifier)
                    .updateOrder(
                      orderId: order.id,
                      orderStatus: status,
                      paymentStatus: payStatus,
                      courier: courierCtrl.text.trim(),
                      trackingNumber: trackingCtrl.text.trim(),
                      note: noteCtrl.text.trim(),
                    );
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(storeProvider.select((s) => s.orders));
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = orders.where((o) {
      if (_statusFilter != null && o.orderStatus != _statusFilter) return false;
      if (q.isNotEmpty) {
        final hay = '${o.orderNumber} ${o.customerName} ${o.phone} ${o.city}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return Column(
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
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search order #, name, phone...',
                  prefixIcon: Icon(Icons.search, size: 18),
                  isDense: true,
                ),
              ),
            ),
            DropdownButton<OrderStatus?>(
              value: _statusFilter,
              hint: const Text('All Statuses'),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Statuses'),
                ),
                for (final s in OrderStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (v) => setState(() => _statusFilter = v),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final order in filtered)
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
              runSpacing: AppSpacing.sm,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        Text(
                          order.orderNumber,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        AppBadge(
                          label: order.orderStatus.label,
                          variant: BadgeVariant.burgundy,
                        ),
                        AppBadge(
                          label: order.paymentStatus.label,
                          variant: order.paymentStatus == PaymentStatus.verified
                              ? BadgeVariant.success
                              : BadgeVariant.gold,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${order.customerName} · ${order.phone} · ${order.city} · ${CurrencyFormatter.formatPkr(order.totalPkr)} (${order.paymentMethod.label})',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: () => _showInvoiceDialog(context, order),
                      icon: const Icon(Icons.receipt_outlined, size: 17),
                      label: const Text('Invoice'),
                    ),
                    PrimaryButton(
                      label: 'Update',
                      compact: true,
                      onPressed: () => _openManageOrderDialog(context, order),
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

class AdminCustomersScreen extends ConsumerWidget {
  const AdminCustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(storeProvider.select((s) => s.orders));
    final byEmail = <String, List<OrderModel>>{};
    for (final o in orders) {
      byEmail.putIfAbsent(o.email.toLowerCase(), () => []).add(o);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Directory (${byEmail.length})',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final entry in byEmail.entries)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(entry.value.first.customerName),
              subtitle: Text(
                '${entry.key} · ${entry.value.first.phone} · ${entry.value.first.city}',
              ),
              trailing: Text(
                '${entry.value.length} order(s) · ${CurrencyFormatter.formatPkr(entry.value.fold(0, (s, o) => s + o.totalPkr))}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
      ],
    );
  }
}

class AdminPaymentsScreen extends ConsumerWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(storeProvider.select((s) => s.orders));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Verification & Refunds',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final o in orders)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                '${o.orderNumber} · ${CurrencyFormatter.formatPkr(o.totalPkr)}',
              ),
              subtitle: Text(
                '${o.paymentMethod.label} · Status: ${o.paymentStatus.label}${o.receiptFileName.isNotEmpty ? ' · Ref: ${o.receiptFileName}' : ''}',
              ),
              trailing: Wrap(
                spacing: 8,
                children: [
                  if (o.paymentStatus != PaymentStatus.verified)
                    PrimaryButton(
                      label: 'Verify',
                      compact: true,
                      onPressed: () => ref
                          .read(storeProvider.notifier)
                          .updateOrder(
                            orderId: o.id,
                            paymentStatus: PaymentStatus.verified,
                            orderStatus: o.orderStatus == OrderStatus.pending
                                ? OrderStatus.confirmed
                                : null,
                            note: 'Payment verified by admin',
                          ),
                    ),
                  if (o.paymentStatus != PaymentStatus.refunded)
                    TextButton(
                      onPressed: () => ref
                          .read(storeProvider.notifier)
                          .updateOrder(
                            orderId: o.id,
                            paymentStatus: PaymentStatus.refunded,
                            orderStatus: OrderStatus.refunded,
                            note: 'Refund recorded by admin',
                          ),
                      child: const Text('Refund'),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
