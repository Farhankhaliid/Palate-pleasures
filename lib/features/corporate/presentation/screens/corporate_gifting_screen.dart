import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/constants/app_constants.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/core/utils/validators.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/app_text_field.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class CorporateGiftingScreen extends ConsumerStatefulWidget {
  const CorporateGiftingScreen({super.key});

  @override
  ConsumerState<CorporateGiftingScreen> createState() =>
      _CorporateGiftingScreenState();
}

class _CorporateGiftingScreenState
    extends ConsumerState<CorporateGiftingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: '2027-01-20');
  final _logoCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _boxType = 'Signature Luxury Box (12 Dates)';
  String _city = 'Lahore';
  int _quantity = 50;
  bool _customBranding = true;
  String? _submittedId;

  static const Map<String, int> _unitRates = {
    'Petite Tasting Box (6 Dates)': 1250,
    'Signature Luxury Box (12 Dates)': 2150,
    'Grand Celebration Box (20 Dates)': 3350,
    'Royal Heritage Hamper (20 Dates + Granola)': 4650,
  };

  @override
  void dispose() {
    _companyCtrl.dispose();
    _contactCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _dateCtrl.dispose();
    _logoCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unitRate = _unitRates[_boxType] ?? 2150;
    final brandingFeePerBox = (_customBranding && _quantity < 51) ? 150 : 0;
    final estimatedBudget = (_quantity * (unitRate + brandingFeePerBox));
    final isDesktop = Responsive.isDesktop(context);

    final estimator = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.deepBurgundy,
        borderRadius: AppRadii.xlRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBadge(
            label: 'INSTANT CORPORATE ESTIMATOR',
            variant: BadgeVariant.gold,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your Brand, Our Artisanal Craft',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: AppColors.warmCream),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Minimum order 30 boxes. Complimentary gold-foiled logo branding on orders of 51+ boxes.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.warmBeige),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Quantity: $_quantity boxes',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.warmCream),
          ),
          Slider(
            min: 30,
            max: 500,
            divisions: 47,
            activeColor: AppColors.artisanGold,
            value: _quantity.toDouble(),
            onChanged: (v) => setState(() => _quantity = v.round()),
          ),
          const Divider(color: Color(0x40F2E7D5), height: 24),
          Text(
            'Estimated Total: ${CurrencyFormatter.formatPkr(estimatedBudget)}',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: AppColors.warmCream),
          ),
          const SizedBox(height: 4),
          Text(
            brandingFeePerBox == 0
                ? 'Logo branding fee waived (51+ boxes)!'
                : 'Includes Rs. 150/box custom logo sticker/sleeve.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.softSand),
          ),
        ],
      ),
    );

    final form = Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppRadii.xlRadius,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: _submittedId != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 48,
                  color: AppColors.success,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Corporate Enquiry Received ($_submittedId)',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Our corporate gifting desk will share your formal quotation and mockup within 4 business hours.',
                ),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: 'Submit Another Enquiry',
                  onPressed: () => setState(() => _submittedId = null),
                ),
              ],
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Request a Tailored Quotation',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Company Name',
                    controller: _companyCtrl,
                    hintText: 'e.g. Indus Ventures Pvt Ltd',
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Company name'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Contact Person',
                          controller: _contactCtrl,
                          validator: (v) => Validators.requiredField(
                            v,
                            label: 'Contact person',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppTextField(
                          label: 'Phone / WhatsApp',
                          controller: _phoneCtrl,
                          validator: Validators.pakistanPhone,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: 'Work Email',
                    controller: _emailCtrl,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: _boxType,
                    decoration: const InputDecoration(
                      labelText: 'Preferred Box',
                    ),
                    items: [
                      for (final k in _unitRates.keys)
                        DropdownMenuItem(value: k, child: Text(k)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _boxType = v);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _city,
                          decoration: const InputDecoration(
                            labelText: 'Delivery City',
                          ),
                          items: [
                            for (final c in AppConstants.pakistanCities)
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _city = v);
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppTextField(
                          label: 'Required Date',
                          controller: _dateCtrl,
                          hintText: 'YYYY-MM-DD',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: 'Logo File Name / Link (Optional)',
                    controller: _logoCtrl,
                    hintText: 'company-logo.svg or Drive link',
                  ),
                  CheckboxListTile(
                    value: _customBranding,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Include Custom Logo Branding & Gift Card',
                    ),
                    onChanged: (v) =>
                        setState(() => _customBranding = v ?? true),
                  ),
                  AppTextField(
                    label: 'Additional Notes',
                    controller: _notesCtrl,
                    maxLines: 3,
                    hintText:
                        'Multi-address dispatch, ribbon colours, message...',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Submit Corporate Enquiry',
                    fullWidth: true,
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      final enq = ref
                          .read(storeProvider.notifier)
                          .submitCorporateEnquiry(
                            companyName: _companyCtrl.text,
                            contactPerson: _contactCtrl.text,
                            phone: _phoneCtrl.text,
                            email: _emailCtrl.text,
                            quantity: _quantity,
                            budgetPkr: estimatedBudget,
                            boxType: _boxType,
                            deliveryCity: _city,
                            requiredDate: _dateCtrl.text,
                            logoFileName: _logoCtrl.text,
                            customBranding: _customBranding,
                            notes: _notesCtrl.text,
                          );
                      setState(() => _submittedId = enq.id);
                    },
                  ),
                ],
              ),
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
          const SectionHeader(
            kicker: 'Executive & Festive Gifting',
            title: 'Corporate Gifting',
            subtitle:
                'Trusted by 200+ companies across Pakistan for Eid hampers, client appreciation, and conference gifting.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: estimator),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 6, child: form),
              ],
            )
          else ...[
            estimator,
            const SizedBox(height: AppSpacing.xl),
            form,
          ],
        ],
      ),
    );
  }
}
