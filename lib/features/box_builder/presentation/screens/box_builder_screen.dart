import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/utils/currency_formatter.dart';
import 'package:nakhla_store/core/utils/responsive.dart';
import 'package:nakhla_store/data/repositories/store_repository.dart';
import 'package:nakhla_store/domain/models/box_and_bundle_models.dart';
import 'package:nakhla_store/domain/models/catalog_models.dart';
import 'package:nakhla_store/shared/widgets/app_badges.dart';
import 'package:nakhla_store/shared/widgets/app_buttons.dart';
import 'package:nakhla_store/shared/widgets/section_header.dart';

class BoxBuilderScreen extends ConsumerStatefulWidget {
  const BoxBuilderScreen({super.key, this.editingCartItemId});

  final String? editingCartItemId;

  @override
  ConsumerState<BoxBuilderScreen> createState() => _BoxBuilderScreenState();
}

class _BoxBuilderScreenState extends ConsumerState<BoxBuilderScreen> {
  String? _selectedBoxId;
  String? _selectedPackagingId;
  final Map<String, int> _flavourQty = {};
  final _giftMessageCtrl = TextEditingController();
  bool _initializedFromEdit = false;

  @override
  void dispose() {
    _giftMessageCtrl.dispose();
    super.dispose();
  }

  void _initEditIfNeeded(StoreState store) {
    if (_initializedFromEdit || widget.editingCartItemId == null) return;
    _initializedFromEdit = true;
    final item = store.cartItems
        .where((i) => i.id == widget.editingCartItemId)
        .firstOrNull;
    final custom = item?.customBox;
    if (custom != null) {
      _selectedBoxId = custom.boxConfigId;
      _selectedPackagingId = custom.packagingId;
      _flavourQty
        ..clear()
        ..addAll(custom.flavourQuantities);
      _giftMessageCtrl.text = custom.giftMessage;
    }
  }

  int get _selectedTotal =>
      _flavourQty.values.fold(0, (sum, count) => sum + count);

  void _applyQuickMix(BoxConfigurationModel box, List<FlavourModel> available) {
    if (available.isEmpty) return;
    _flavourQty.clear();
    final pickCount = available.length >= 4 ? 4 : available.length;
    final perFlavour = box.capacity ~/ pickCount;
    var remainder = box.capacity % pickCount;
    for (var i = 0; i < pickCount; i++) {
      final f = available[i];
      final desired = perFlavour + (remainder > 0 ? 1 : 0);
      if (remainder > 0) remainder--;
      _flavourQty[f.id] = desired.clamp(0, f.stockPieces);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    _initEditIfNeeded(store);

    final boxes = store.boxConfigurations.where((b) => b.isActive).toList();
    if (boxes.isEmpty) {
      return const Center(child: Text('No box configurations available.'));
    }

    final activeBox =
        boxes.where((b) => b.id == _selectedBoxId).firstOrNull ?? boxes.first;
    final packagingList = activeBox.packagingOptions;
    final activePackaging =
        packagingList.where((p) => p.id == _selectedPackagingId).firstOrNull ??
        (packagingList.isNotEmpty
            ? packagingList.first
            : const PackagingOption(
                id: 'default',
                name: 'Standard Box',
                description: '',
                extraCostPkr: 0,
              ));

    final flavours = store.flavours;
    final availableFlavours = flavours
        .where((f) => f.isAvailable && f.stockPieces > 0)
        .toList();

    final remaining = (activeBox.capacity - _selectedTotal).clamp(
      0,
      activeBox.capacity,
    );
    final isComplete = _selectedTotal == activeBox.capacity;

    var datesCost = 0;
    final selectedAllergens = <String>{};
    final selectedFlavourNames = <String, String>{};
    for (final entry in _flavourQty.entries) {
      if (entry.value <= 0) continue;
      final flv = flavours.where((f) => f.id == entry.key).firstOrNull;
      if (flv != null) {
        datesCost += flv.pricePerPiecePkr * entry.value;
        selectedAllergens.addAll(flv.allergens);
        selectedFlavourNames[flv.id] = flv.name;
      }
    }

    final totalPricePkr =
        activeBox.basePricePkr +
        activeBox.customizationFeePkr +
        activePackaging.extraCostPkr +
        datesCost;

    final isDesktop = Responsive.isDesktop(context);

    final builderSteps = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step 1: Box Size
        Text(
          '1. Choose Your Box Size',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final box in boxes)
              InkWell(
                onTap: () => setState(() {
                  _selectedBoxId = box.id;
                  _selectedPackagingId = box.packagingOptions.isNotEmpty
                      ? box.packagingOptions.first.id
                      : null;
                  if (_selectedTotal > box.capacity) {
                    _flavourQty.clear();
                  }
                }),
                borderRadius: AppRadii.lgRadius,
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: activeBox.id == box.id
                        ? AppColors.deepBurgundy
                        : AppColors.pureWhite,
                    borderRadius: AppRadii.lgRadius,
                    border: Border.all(
                      color: activeBox.id == box.id
                          ? AppColors.deepBurgundy
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${box.capacity} Dates',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: activeBox.id == box.id
                              ? AppColors.softSand
                              : AppColors.artisanGold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        box.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: activeBox.id == box.id
                                  ? AppColors.warmCream
                                  : AppColors.chocolateBrown,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Box base: ${CurrencyFormatter.formatPkr(box.basePricePkr)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: activeBox.id == box.id
                              ? AppColors.warmBeige
                              : AppColors.mutedCocoa,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.xl),

        // Step 2: Flavour Selection
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              '2. Pick Your Flavours ($_selectedTotal / ${activeBox.capacity} Dates)',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () => _applyQuickMix(activeBox, availableFlavours),
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('Chef’s Assortment'),
                ),
                if (_selectedTotal > 0)
                  TextButton(
                    onPressed: () => setState(() => _flavourQty.clear()),
                    child: const Text('Reset'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LinearProgressIndicator(
          value:
              (activeBox.capacity == 0
                      ? 0.0
                      : _selectedTotal / activeBox.capacity)
                  .clamp(0.0, 1.0),
          minHeight: 8,
          borderRadius: AppRadii.pillRadius,
          backgroundColor: AppColors.warmBeige,
          valueColor: AlwaysStoppedAnimation<Color>(
            isComplete ? AppColors.success : AppColors.deepBurgundy,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isComplete
              ? 'Box is full! Ready to add packaging & gift message.'
              : 'Select $remaining more date${remaining == 1 ? '' : 's'} to fill your ${activeBox.name}.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isComplete ? AppColors.success : AppColors.mutedCocoa,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth < 520 ? 1 : 2;
            const gap = AppSpacing.sm;
            final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final flv in flavours)
                  SizedBox(
                    width: cardW,
                    child: _FlavourPickerCard(
                      flavour: flv,
                      quantity: _flavourQty[flv.id] ?? 0,
                      canAdd:
                          flv.isAvailable &&
                          remaining > 0 &&
                          (_flavourQty[flv.id] ?? 0) < flv.stockPieces &&
                          (_flavourQty[flv.id] ?? 0) <
                              activeBox.maxQtyPerFlavour,
                      onIncrement: () => setState(() {
                        _flavourQty[flv.id] = (_flavourQty[flv.id] ?? 0) + 1;
                      }),
                      onDecrement: () => setState(() {
                        final current = _flavourQty[flv.id] ?? 0;
                        if (current <= 1) {
                          _flavourQty.remove(flv.id);
                        } else {
                          _flavourQty[flv.id] = current - 1;
                        }
                      }),
                    ),
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: AppSpacing.xl),

        // Step 3: Packaging
        Text(
          '3. Select Gift Packaging',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final pkg in packagingList)
              ChoiceChip(
                label: Text(
                  '${pkg.name}${pkg.extraCostPkr > 0 ? ' (+${CurrencyFormatter.formatPkr(pkg.extraCostPkr)})' : ' (Included)'}',
                ),
                selected: activePackaging.id == pkg.id,
                onSelected: (_) =>
                    setState(() => _selectedPackagingId = pkg.id),
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.xl),

        // Step 4: Gift Message
        Text(
          '4. Personal Gift Note (Optional)',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _giftMessageCtrl,
          maxLines: 3,
          maxLength: 200,
          decoration: const InputDecoration(
            hintText: 'Write a handwritten-style greeting card message...',
          ),
        ),
      ],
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Your Custom Box',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            '${activeBox.name} · ${activeBox.capacity} Dates',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Divider(height: 24),
          if (_selectedTotal == 0)
            Text(
              'No flavours chosen yet. Pick flavours from the left or tap "Chef’s Assortment".',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            for (final entry in _flavourQty.entries)
              if (entry.value > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${selectedFlavourNames[entry.key] ?? entry.key} × ${entry.value}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.chocolateBrown),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatPkr(
                          (flavours
                                      .where((f) => f.id == entry.key)
                                      .firstOrNull
                                      ?.pricePerPiecePkr ??
                                  0) *
                              entry.value,
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
          const Divider(height: 24),
          _PriceLine('Box & Trays', activeBox.basePricePkr),
          _PriceLine(
            'Hand-Packing & Customization',
            activeBox.customizationFeePkr,
          ),
          _PriceLine(
            'Packaging (${activePackaging.name})',
            activePackaging.extraCostPkr,
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: Theme.of(context).textTheme.titleLarge),
              Text(
                CurrencyFormatter.formatPkr(totalPricePkr),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.deepBurgundy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (selectedAllergens.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.warningTint,
                borderRadius: AppRadii.mdRadius,
              ),
              child: Text(
                'Allergens: ${selectedAllergens.join(', ')}.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.chocolateBrown,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Note: Made-to-order custom boxes require Bank Transfer, Easypaisa, or JazzCash at checkout (COD not applicable).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: isComplete
                ? (widget.editingCartItemId != null
                      ? 'Update Custom Box'
                      : 'Add Custom Box to Cart')
                : 'Select $remaining More Date${remaining == 1 ? '' : 's'}',
            icon: Icons.shopping_bag_outlined,
            fullWidth: true,
            onPressed: isComplete
                ? () {
                    final selection = CustomBoxSelection(
                      boxConfigId: activeBox.id,
                      boxName: activeBox.name,
                      capacity: activeBox.capacity,
                      flavourQuantities: Map<String, int>.from(_flavourQty),
                      flavourNames: selectedFlavourNames,
                      packagingId: activePackaging.id,
                      packagingName: activePackaging.name,
                      packagingCostPkr: activePackaging.extraCostPkr,
                      giftMessage: _giftMessageCtrl.text.trim(),
                      unitPricePkr: totalPricePkr,
                    );
                    ref
                        .read(storeProvider.notifier)
                        .addCustomBoxToCart(
                          selection,
                          replaceItemId: widget.editingCartItemId,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Your custom box has been saved to cart!',
                        ),
                      ),
                    );
                    context.go(RoutePaths.cart);
                  }
                : null,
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
          const SectionHeader(
            kicker: 'Bespoke Confections',
            title: 'Make Your Own Box',
            subtitle:
                'Choose your box size, curate your favourite handcrafted flavours, and finish with luxury gifting touches.',
            alignment: CrossAxisAlignment.start,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: builderSteps),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 4, child: summaryCard),
              ],
            )
          else ...[
            builderSteps,
            const SizedBox(height: AppSpacing.xl),
            summaryCard,
          ],
        ],
      ),
    );
  }
}

class _FlavourPickerCard extends StatelessWidget {
  const _FlavourPickerCard({
    required this.flavour,
    required this.quantity,
    required this.canAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  final FlavourModel flavour;
  final int quantity;
  final bool canAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final isSelected = quantity > 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(
          color: isSelected ? AppColors.deepBurgundy : AppColors.borderLight,
          width: isSelected ? 1.8 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Color(flavour.accentHex),
              borderRadius: AppRadii.mdRadius,
            ),
            alignment: Alignment.center,
            child: Text(
              flavour.name.substring(0, 1),
              style: const TextStyle(
                color: AppColors.warmCream,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      flavour.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (flavour.isNew)
                      const AppBadge(label: 'NEW', variant: BadgeVariant.gold),
                  ],
                ),
                Text(
                  '${CurrencyFormatter.formatPkr(flavour.pricePerPiecePkr)} / date · ${flavour.caloriesPerPiece} kcal',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: quantity > 0 ? onDecrement : null,
                icon: const Icon(Icons.remove_circle_outline, size: 22),
              ),
              SizedBox(
                width: 24,
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                onPressed: canAdd ? onIncrement : null,
                icon: const Icon(
                  Icons.add_circle,
                  size: 22,
                  color: AppColors.deepBurgundy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine(this.label, this.amountPkr);
  final String label;
  final int amountPkr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            amountPkr == 0
                ? 'Included'
                : CurrencyFormatter.formatPkr(amountPkr),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.chocolateBrown,
            ),
          ),
        ],
      ),
    );
  }
}
