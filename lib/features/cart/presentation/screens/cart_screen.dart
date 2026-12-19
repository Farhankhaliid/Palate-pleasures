import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponCtrl = TextEditingController();
  String? _couponMessage;
  bool _couponIsError = false;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final items = store.cartItems;
    final subtotal = store.cartSubtotalPkr;
    final discount = store.cartCouponDiscountPkr;
    final deliveryFee = store.deliveryFeeFor(subtotal - discount);
    final total = (subtotal - discount + deliveryFee).clamp(0, 99999999);
    final isDesktop = Responsive.isDesktop(context);

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            kicker: 'Shopping Bag',
            title: 'Your Cart (${store.cartItemCount})',
            alignment: CrossAxisAlignment.start,
            trailing: items.isNotEmpty
                ? TextButton.icon(
                    onPressed: () =>
                        ref.read(storeProvider.notifier).clearCart(),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Clear Cart'),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (items.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Column(
                  children: [
                    const Icon(Icons.shopping_bag_outlined, size: 54),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Your cart is currently empty',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Explore our signature chocolate dates or design your own custom box.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        PrimaryButton(
                          label: 'Shop Collection',
                          onPressed: () => context.go(RoutePaths.shop),
                        ),
                        SecondaryButton(
                          label: 'Make Your Own Box',
                          onPressed: () => context.go(RoutePaths.boxBuilder),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Flex(
              direction: isDesktop ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: isDesktop ? 7 : 0,
                  child: Column(
                    children: [
                      for (final item in items)
                        Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.pureWhite,
                            borderRadius: AppRadii.lgRadius,
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Color(item.accentHex),
                                  borderRadius: AppRadii.mdRadius,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  item.isCustomBox
                                      ? Icons.card_giftcard_outlined
                                      : Icons.bakery_dining_outlined,
                                  color: AppColors.warmCream,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          item.title,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        if (item.isCustomBox)
                                          const AppBadge(
                                            label: 'CUSTOM BOX',
                                            variant: BadgeVariant.gold,
                                          ),
                                      ],
                                    ),
                                    if (item.variantTitle.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        item.variantTitle,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                    if (item
                                            .customBox
                                            ?.giftMessage
                                            .isNotEmpty ??
                                        false) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        'Gift note: "${item.customBox!.giftMessage}"',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              fontStyle: FontStyle.italic,
                                            ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 12,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: AppRadii.pillRadius,
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.remove,
                                                  size: 16,
                                                ),
                                                onPressed: () => ref
                                                    .read(
                                                      storeProvider.notifier,
                                                    )
                                                    .updateCartQuantity(
                                                      item.id,
                                                      item.quantity - 1,
                                                    ),
                                              ),
                                              Text(
                                                '${item.quantity}',
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.titleSmall,
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.add,
                                                  size: 16,
                                                ),
                                                onPressed: () => ref
                                                    .read(
                                                      storeProvider.notifier,
                                                    )
                                                    .updateCartQuantity(
                                                      item.id,
                                                      item.quantity + 1,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (item.isCustomBox)
                                          TextButton(
                                            onPressed: () => context.go(
                                              '${RoutePaths.boxBuilder}?edit=${Uri.encodeQueryComponent(item.id)}',
                                            ),
                                            child: const Text('Edit Box'),
                                          ),
                                        TextButton(
                                          onPressed: () => ref
                                              .read(storeProvider.notifier)
                                              .removeCartItem(item.id),
                                          child: const Text('Remove'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                CurrencyFormatter.formatPkr(item.lineTotalPkr),
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: AppColors.deepBurgundy,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  width: isDesktop ? AppSpacing.xl : 0,
                  height: isDesktop ? 0 : AppSpacing.lg,
                ),
                Expanded(
                  flex: isDesktop ? 4 : 0,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite,
                      borderRadius: AppRadii.xlRadius,
                      border: Border.all(color: AppColors.border),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Order Summary',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Coupon input
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _couponCtrl,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  hintText: 'Coupon code (e.g. WELCOME10)',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SecondaryButton(
                              label: 'Apply',
                              compact: true,
                              onPressed: () {
                                final err = ref
                                    .read(storeProvider.notifier)
                                    .applyCoupon(_couponCtrl.text);
                                setState(() {
                                  _couponIsError = err != null;
                                  _couponMessage =
                                      err ?? 'Coupon applied successfully!';
                                });
                              },
                            ),
                          ],
                        ),
                        if (_couponMessage != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _couponMessage!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: _couponIsError
                                      ? AppColors.error
                                      : AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                        if (store.appliedCouponCode.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              AppBadge(
                                label: 'CODE: ${store.appliedCouponCode}',
                                variant: BadgeVariant.success,
                              ),
                              TextButton(
                                onPressed: () {
                                  ref
                                      .read(storeProvider.notifier)
                                      .removeCoupon();
                                  setState(() => _couponMessage = null);
                                },
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        ],
                        const Divider(height: 24),
                        _SummaryRow(
                          'Subtotal',
                          CurrencyFormatter.formatPkr(subtotal),
                        ),
                        if (discount > 0)
                          _SummaryRow(
                            'Coupon Discount',
                            '-${CurrencyFormatter.formatPkr(discount)}',
                            highlight: AppColors.success,
                          ),
                        _SummaryRow(
                          'Standard Delivery',
                          deliveryFee == 0
                              ? 'FREE'
                              : CurrencyFormatter.formatPkr(deliveryFee),
                          highlight: deliveryFee == 0
                              ? AppColors.success
                              : null,
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Estimated Total',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              CurrencyFormatter.formatPkr(total),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: AppColors.deepBurgundy,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Extra ${store.settings.prepaidDiscountPercent}% discount applies automatically when you choose Bank Transfer at checkout.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        PrimaryButton(
                          label: 'Proceed to Checkout',
                          icon: Icons.lock_outline,
                          fullWidth: true,
                          onPressed: () => context.go(RoutePaths.checkout),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.highlight});
  final String label;
  final String value;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: highlight ?? AppColors.chocolateBrown,
            ),
          ),
        ],
      ),
    );
  }
}
