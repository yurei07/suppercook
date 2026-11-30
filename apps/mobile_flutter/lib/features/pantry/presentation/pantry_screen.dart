// Pantry screen: card grid with emoji, quantity editing, API sync.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions.dart';
import '../../../core/ingredient_emoji.dart';
import '../../../data/models/ingredient.dart';
import '../../../data/models/localized_text.dart';
import '../../../data/providers/api_providers.dart';
import '../../../data/providers/pantry_provider.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_states.dart';

const _unitChoices = ['g', 'ml', 'pcs'];

class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  void _openProductSheet(
    BuildContext context,
    WidgetRef ref, [
    Ingredient? existing,
  ]) {
    final l10n = context.l10n;
    final nameController = TextEditingController(
      text: existing?.name.en ?? '',
    );
    final amountController = TextEditingController(
      text: existing == null ? '' : _formatAmount(existing.amount),
    );
    var unit = existing?.unit ?? 'pcs';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) => Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? l10n.addProduct : l10n.editProduct,
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    // Live emoji preview — the card comes alive right away.
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        ingredientEmojiByName(nameController.text),
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextField(
                        controller: nameController,
                        autofocus: existing == null,
                        textCapitalization: TextCapitalization.sentences,
                        decoration:
                            InputDecoration(hintText: l10n.productName),
                        onChanged: (_) => setSheetState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: amountController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: l10n.quantityLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SegmentedButton<String>(
                      segments: [
                        for (final choice in _unitChoices)
                          ButtonSegment(value: choice, label: Text(choice)),
                      ],
                      selected: {unit},
                      onSelectionChanged: (selection) =>
                          setSheetState(() => unit = selection.first),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppPrimaryButton(
                  label: existing == null
                      ? l10n.addToPantry
                      : l10n.save,
                  onPressed: () {
                    _save(
                      ref,
                      nameController.text,
                      double.tryParse(
                            amountController.text.replaceAll(',', '.'),
                          ) ??
                          1,
                      unit,
                      existing,
                    );
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _formatAmount(double amount) =>
      amount == amount.roundToDouble()
          ? amount.toInt().toString()
          : amount.toStringAsFixed(1);

  void _save(
    WidgetRef ref,
    String name,
    double amount,
    String unit, [
    Ingredient? existing,
  ]) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final notifier = ref.read(pantryProvider.notifier);
    if (existing != null) {
      notifier.remove(existing.id);
    }
    notifier.add(
      Ingredient(
        id: existing?.id ??
            'custom_${DateTime.now().microsecondsSinceEpoch}',
        name: LocalizedText.same(trimmed),
        amount: amount,
        unit: unit,
        category: existing?.category ?? IngredientCategory.other,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = ref.watch(pantryProvider);
    final desktop = context.isDesktopLayout;
    // Live API mode: pull the server inventory into the pantry.
    ref.watch(pantrySyncProvider);

    final grouped = <IngredientCategory, List<Ingredient>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    final order = [
      IngredientCategory.produce,
      IngredientCategory.dairy,
      IngredientCategory.pantry,
      IngredientCategory.other,
    ].where((category) => grouped[category]?.isNotEmpty ?? false).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: items.isEmpty
              ? SizedBox(
                  height: MediaQuery.sizeOf(context).height,
                  child: AppEmptyState(
                    icon: Icons.kitchen_outlined,
                    title: l10n.pantryEmpty,
                    body: l10n.pantryEmptyBody,
                    actionLabel: l10n.emptyPantryCta,
                    onAction: () => context.push('/scan'),
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.only(
                    top: AppSpacing.md,
                    bottom: desktop ? AppSpacing.xxl : 110,
                  ),
                  child: ContentConstraint(
                    maxWidth: 980,
                    horizontalPadding: context.pagePadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppPageHeader(
                          title: l10n.pantryTitle,
                          subtitle: l10n.pantrySubtitle(items.length),
                          onBack: () => context.pop(),
                          actions: [
                            AppIconButton(
                              icon: Icons.add_rounded,
                              tooltip: l10n.addProduct,
                              onPressed: () =>
                                  _openProductSheet(context, ref),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Scan button as its own wide button to avoid overflow.
                        AppGhostButton(
                          label: l10n.emptyPantryCta,
                          icon: Icons.camera_alt_outlined,
                          onPressed: () => context.push('/scan'),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        for (final category in order) ...[
                          Text(
                            categoryLabel(context, category).toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: desktop ? 4 : 2,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 2.6,
                            ),
                            itemCount: grouped[category]!.length,
                            itemBuilder: (context, index) {
                              final ingredient = grouped[category]![index];
                              return _PantryCard(
                                ingredient: ingredient,
                                onEdit: () => _openProductSheet(
                                  context,
                                  ref,
                                  ingredient,
                                ),
                                onDelete: () => ref
                                    .read(pantryProvider.notifier)
                                    .remove(ingredient.id),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Product card: large emoji, name, quantity. Tap to edit
/// (quantity/units), close icon to delete.
class _PantryCard extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PantryCard({
    required this.ingredient,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  ingredient.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      ingredient.name.resolve(locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      ingredient.quantityLabel(locale),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 30,
                height: 30,
                child: IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.close_rounded, size: 16),
                  color: AppColors.textTertiary,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
