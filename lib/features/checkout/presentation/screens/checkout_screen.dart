import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/constants/app_constants.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/core/utils/validators.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/commerce_models.dart';
import 'package:nakhla_store/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/app_text_field.dart';
import 'package:uuid/uuid.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();
  final _receiptRefCtrl = TextEditingController();

  String _city = 'Lahore';
  PaymentMethod _paymentMethod = PaymentMethod.bankTransfer;
  bool _whatsappActiveConfirmed = true;
  bool _submitting = false;
  late String _idempotencyKey;
  OrderModel? _confirmedOrder;

  @override
  void initState() {
    super.initState();
    _idempotencyKey = const Uuid().v4();
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _nameCtrl.text = user.displayName;
      _emailCtrl.text = user.email;
      _phoneCtrl.text = user.phone;
      _whatsappCtrl.text = user.whatsapp.isNotEmpty
          ? user.whatsapp
          : user.phone;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    _areaCtrl.dispose();
    _addressCtrl.dispose();
    _postalCtrl.dispose();
    _instructionsCtrl.dispose();
    _receiptRefCtrl.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_whatsappActiveConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please confirm your WhatsApp number is active for order confirmation.',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final order = ref
          .read(storeProvider.notifier)
          .placeOrder(
            idempotencyKey: _idempotencyKey,
            userId: ref.read(currentUserProvider)?.uid,
            customerName: _nameCtrl.text,
            email: _emailCtrl.text,
            phone: _phoneCtrl.text,
            whatsapp: _whatsappCtrl.text,
            city: _city,
            area: _areaCtrl.text,
            address: _addressCtrl.text,
            postalCode: _postalCtrl.text,
            deliveryInstructions: _instructionsCtrl.text,
            paymentMethod: _paymentMethod,
            receiptFileName: _receiptRefCtrl.text.trim(),
          );
      setState(() {
        _confirmedOrder = order;
        _submitting = false;
      });
    } catch (e) {
      setState(() => _submitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);

    if (_confirmedOrder != null) {
      final order = _confirmedOrder!;
      return ResponsiveContainer(
        maxWidth: 700,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xxl,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColors.pureWhite,
            borderRadius: AppRadii.xlRadius,
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.check_circle,
                size: 58,
                color: AppColors.success,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Order Confirmed!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Order ID: ${order.orderNumber}',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppColors.deepBurgundy),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Thank you, ${order.customerName}. We have received your order for ${CurrencyFormatter.formatPkr(order.totalPkr)} via ${order.paymentMethod.label}. Our team will confirm dispatch on WhatsApp (${order.whatsapp}).',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  PrimaryButton(
                    label: 'Track Order',
                    onPressed: () => context.go(
                      '${RoutePaths.trackOrder}?order=${order.orderNumber}',
                    ),
                  ),
                  SecondaryButton(
                    label: 'Continue Shopping',
                    onPressed: () => context.go(RoutePaths.shop),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (store.cartItems.isEmpty) {
      return ResponsiveContainer(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            Text(
              'Your cart is empty',
              style: Theme.of(context).textTheme.headlineMedium,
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

    final codAllowed = store.cartAllowsCod;
    if (!codAllowed && _paymentMethod == PaymentMethod.cod) {
      _paymentMethod = PaymentMethod.bankTransfer;
    }

    final subtotal = store.cartSubtotalPkr;
    final couponDiscount = store.cartCouponDiscountPkr;
    final afterCoupon = (subtotal - couponDiscount).clamp(0, subtotal);
    final prepaidDiscount = _paymentMethod == PaymentMethod.bankTransfer
        ? ((afterCoupon * store.settings.prepaidDiscountPercent) / 100).round()
        : 0;
    final deliveryFee = store.deliveryFeeFor(afterCoupon - prepaidDiscount);
    final total = (afterCoupon - prepaidDiscount + deliveryFee).clamp(
      0,
      99999999,
    );
    final isDesktop = Responsive.isDesktop(context);

    final formWidget = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '1. Contact & Delivery Details (Pakistan)',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Full Name',
            controller: _nameCtrl,
            hintText: 'Ayesha Khan',
            validator: (v) => Validators.requiredField(v, label: 'Full name'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Phone Number',
                  controller: _phoneCtrl,
                  hintText: '03001234567',
                  keyboardType: TextInputType.phone,
                  validator: Validators.pakistanPhone,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: 'WhatsApp Number',
                  controller: _whatsappCtrl,
                  hintText: '03001234567',
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      Validators.pakistanPhone(v, label: 'WhatsApp number'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'Email Address',
            controller: _emailCtrl,
            hintText: 'ayesha@example.com',
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'City',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.chocolateBrown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _city,
                      items: [
                        for (final c in AppConstants.pakistanCities)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _city = v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: 'Area / Sector / Town',
                  controller: _areaCtrl,
                  hintText: 'DHA Phase 5, Gulberg, F-7...',
                  validator: (v) => Validators.requiredField(v, label: 'Area'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'Complete Street Address',
            controller: _addressCtrl,
            hintText: 'House #, Street #, Block, Nearest Landmark',
            maxLines: 2,
            validator: (v) => Validators.requiredField(v, label: 'Address'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Postal Code (Optional)',
                  controller: _postalCtrl,
                  hintText: '54000',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: 'Delivery Instructions (Optional)',
                  controller: _instructionsCtrl,
                  hintText: 'Call before arrival / leave at gate',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // Payment Methods
          Text(
            '2. Payment Method',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final method in PaymentMethod.values)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.mdRadius,
                side: BorderSide(
                  color: _paymentMethod == method
                      ? AppColors.deepBurgundy
                      : AppColors.borderLight,
                  width: _paymentMethod == method ? 1.8 : 1,
                ),
              ),
              child: ListTile(
                enabled: method != PaymentMethod.cod || codAllowed,
                leading: Icon(
                  _paymentMethod == method
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: _paymentMethod == method
                      ? AppColors.deepBurgundy
                      : AppColors.mutedCocoa,
                ),
                title: Text(method.label),
                subtitle: method == PaymentMethod.cod && !codAllowed
                    ? const Text(
                        'Unavailable for custom boxes or orders above COD limit.',
                      )
                    : null,
                onTap: (method == PaymentMethod.cod && !codAllowed)
                    ? null
                    : () => setState(() => _paymentMethod = method),
              ),
            ),

          if (_paymentMethod != PaymentMethod.cod) ...[
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.warmBeige,
                borderRadius: AppRadii.mdRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _paymentMethod == PaymentMethod.bankTransfer
                        ? store.settings.bankAccountDetails
                        : _paymentMethod == PaymentMethod.easypaisa
                        ? 'Easypaisa Account: ${store.settings.easypaisaNumber}'
                        : 'JazzCash Account: ${store.settings.jazzcashNumber}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.chocolateBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: 'Payment Receipt Reference / File Name (Optional)',
                    controller: _receiptRefCtrl,
                    hintText: 'e.g. TXN-889210 or receipt-screenshot.png',
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          CheckboxListTile(
            value: _whatsappActiveConfirmed,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'My WhatsApp number is active for order confirmation & courier updates.',
            ),
            onChanged: (v) =>
                setState(() => _whatsappActiveConfirmed = v ?? false),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Complete Order · ${CurrencyFormatter.formatPkr(total)}',
            icon: Icons.check_circle_outline,
            fullWidth: true,
            isLoading: _submitting,
            onPressed: _placeOrder,
          ),
        ],
      ),
    );

    final summaryCard = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppRadii.xlRadius,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Summary',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              AppBadge(
                label: '${store.cartItemCount} ITEMS',
                variant: BadgeVariant.gold,
              ),
            ],
          ),
          const Divider(height: 24),
          for (final item in store.cartItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.title} × ${item.quantity}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (item.variantTitle.isNotEmpty)
                          Text(
                            item.variantTitle,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatPkr(item.lineTotalPkr),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          const Divider(height: 20),
          _Line('Subtotal', CurrencyFormatter.formatPkr(subtotal)),
          if (couponDiscount > 0)
            _Line(
              'Coupon (${store.appliedCouponCode})',
              '-${CurrencyFormatter.formatPkr(couponDiscount)}',
              color: AppColors.success,
            ),
          if (prepaidDiscount > 0)
            _Line(
              'Bank Transfer Bonus (-${store.settings.prepaidDiscountPercent}%)',
              '-${CurrencyFormatter.formatPkr(prepaidDiscount)}',
              color: AppColors.success,
            ),
          _Line(
            'Delivery',
            deliveryFee == 0
                ? 'FREE'
                : CurrencyFormatter.formatPkr(deliveryFee),
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Payable',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                CurrencyFormatter.formatPkr(total),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.deepBurgundy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return ResponsiveContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Checkout', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: AppSpacing.lg),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: formWidget),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 4, child: summaryCard),
              ],
            )
          else ...[
            summaryCard,
            const SizedBox(height: AppSpacing.xl),
            formWidget,
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
