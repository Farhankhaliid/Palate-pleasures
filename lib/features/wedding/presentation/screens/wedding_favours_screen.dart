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

class WeddingFavoursScreen extends ConsumerStatefulWidget {
  const WeddingFavoursScreen({super.key});

  @override
  ConsumerState<WeddingFavoursScreen> createState() =>
      _WeddingFavoursScreenState();
}

class _WeddingFavoursScreenState extends ConsumerState<WeddingFavoursScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(text: '2027-02-14');
  final _msgCtrl = TextEditingController(text: 'Nikah Mubarak');

  String _eventType = 'Nikah';
  String _packaging = '2-Date Velvet Ribbon Pouch';
  String _theme = 'Ivory & Burgundy';
  String _city = 'Lahore';
  int _quantity = 100;
  String? _submittedId;

  static const Map<String, int> _pouchRates = {
    '2-Date Velvet Ribbon Pouch': 420,
    '4-Date Keepsake Mini Box': 880,
    '6-Date Gold Foil Favour Box': 1290,
  };

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perFavour = _pouchRates[_packaging] ?? 420;
    final estimatedTotal = perFavour * _quantity;
    final isDesktop = Responsive.isDesktop(context);

    final configurator = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmBeige,
        borderRadius: AppRadii.xlRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppBadge(
            label: 'WEDDING FAVOUR CONFIGURATOR',
            variant: BadgeVariant.burgundy,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Design Your Nikah, Mehndi or Walima Favours',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Packaging Style',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pkg in _pouchRates.keys)
                ChoiceChip(
                  label: Text(pkg),
                  selected: _packaging == pkg,
                  onSelected: (_) => setState(() => _packaging = pkg),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Ribbon & Card Theme',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in const [
                'Ivory & Burgundy',
                'Gold & Emerald',
                'Blush & Pearl',
                'Classic White & Gold',
              ])
                ChoiceChip(
                  label: Text(t),
                  selected: _theme == t,
                  onSelected: (_) => setState(() => _theme = t),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Quantity: $_quantity favours (MOQ 50)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            min: 50,
            max: 600,
            divisions: 55,
            value: _quantity.toDouble(),
            onChanged: (v) => setState(() => _quantity = v.round()),
          ),
          const Divider(height: 24),
          Text(
            'Estimated Total: ${CurrencyFormatter.formatPkr(estimatedTotal)}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.deepBurgundy,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${CurrencyFormatter.formatPkr(perFavour)} per favour · Freshly packed 48 hours before your event.',
            style: Theme.of(context).textTheme.bodySmall,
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
                  Icons.favorite,
                  size: 46,
                  color: AppColors.deepBurgundy,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Wedding Enquiry Saved ($_submittedId)',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Our wedding gifting stylist will reach out on WhatsApp with ribbon samples and a custom quote.',
                ),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: 'New Enquiry',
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
                    'Book Your Event Date',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Your Name / Couple Name',
                    controller: _nameCtrl,
                    hintText: 'e.g. Fatima & Saad',
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Name'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: 'WhatsApp / Phone Number',
                    controller: _phoneCtrl,
                    validator: Validators.pakistanPhone,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _eventType,
                          decoration: const InputDecoration(labelText: 'Event'),
                          items: const [
                            DropdownMenuItem(
                              value: 'Nikah',
                              child: Text('Nikah'),
                            ),
                            DropdownMenuItem(
                              value: 'Mehndi',
                              child: Text('Mehndi'),
                            ),
                            DropdownMenuItem(
                              value: 'Barat',
                              child: Text('Barat'),
                            ),
                            DropdownMenuItem(
                              value: 'Walima',
                              child: Text('Walima'),
                            ),
                            DropdownMenuItem(
                              value: 'Other',
                              child: Text('Other'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _eventType = v);
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppTextField(
                          label: 'Event Date',
                          controller: _dateCtrl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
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
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: 'Custom Card / Ribbon Message',
                    controller: _msgCtrl,
                    maxLines: 2,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Request Wedding Quotation',
                    fullWidth: true,
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      final enq = ref
                          .read(storeProvider.notifier)
                          .submitWeddingEnquiry(
                            customerName: _nameCtrl.text,
                            phone: _phoneCtrl.text,
                            eventType: _eventType,
                            eventDate: _dateCtrl.text,
                            quantity: _quantity,
                            budgetPkr: estimatedTotal,
                            packaging: _packaging,
                            theme: _theme,
                            deliveryCity: _city,
                            customMessage: _msgCtrl.text,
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
            kicker: 'Nikah · Mehndi · Walima',
            title: 'Wedding Favours & Bid Boxes',
            subtitle:
                'Handcrafted chocolate-stuffed dates dressed in satin ribbons and custom calligraphy tags for your celebration.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: configurator),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 5, child: form),
              ],
            )
          else ...[
            configurator,
            const SizedBox(height: AppSpacing.xl),
            form,
          ],
        ],
      ),
    );
  }
}
