// Weekly planner screen: day tabs, meal slots, plan generation.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/extensions.dart';
import '../../../data/api/api_repository.dart';
import '../../../data/models/recipe.dart';
import '../../../data/providers/api_providers.dart';
import '../../../data/providers/data_source_provider.dart';
import '../../../data/providers/planner_provider.dart';
import '../../../data/providers/recipe_provider.dart';
import '../../../data/storage/app_storage.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/recipe_cards.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  late int _selectedDay;
  late final DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    _selectedDay = now.weekday - 1;
  }

  Recipe? _recipeById(List<Recipe> recipes, String? id) {
    if (id == null) return null;
    for (final recipe in recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void _showAddMeal(String mealKey) {
    final recipes = ref.read(recipesProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          builder: (context, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            children: [
              Text(
                context.l10n.addMeal,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final recipe in recipes) ...[
                RecipeMiniTile(
                  recipe: recipe,
                  onTap: () {
                    ref
                        .read(plannerProvider.notifier)
                        .setMeal(_selectedDay, mealKey, recipe.id);
                    Navigator.of(sheetContext).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _generatePlan() async {
    final source = ref.read(dataSourceProvider);
    if (source == DataSource.api) {
      await _generateViaApi();
      return;
    }

    final recipes = ref.read(recipesProvider);
    final lunch = recipes.where((recipe) => recipe.id == 'harvest_bowl').first;
    final dinners = [
      'salmon_bowl',
      'tomato_pasta',
      'pumpkin_soup',
      'mushroom_pizza',
      'green_salad',
      'harvest_bowl',
      'tomato_pasta',
    ];
    final breakfasts = [
      'berry_pancakes',
      'avocado_toast',
      'berry_pancakes',
      'avocado_toast',
      'berry_pancakes',
      'avocado_toast',
      'berry_pancakes',
    ];
    final plan = <int, Map<String, String>>{
      for (var day = 0; day < 7; day++)
        day: {
          'breakfast': breakfasts[day],
          'lunch': lunch.id,
          'dinner': dinners[day],
        },
    };
    ref.read(plannerProvider.notifier).replaceAll(plan);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.planGenerated)),
    );
  }

  /// Live API mode: the server assembles the week from the known recipe pool
  /// (local catalog + generated cache) and saves it.
  Future<void> _generateViaApi() async {
    final pool = <String, Recipe>{
      for (final recipe in ref.read(recipesProvider)) recipe.id: recipe,
      ...ref.read(remoteRecipesProvider),
    };

    try {
      final meals = await ref
          .read(apiRepositoryProvider)
          .generateWeekPlan(
            AppStorage.dateKey(currentWeekStart()),
            pool.values.toList(),
          );
      ref
          .read(remoteRecipesProvider.notifier)
          .putAll([for (final meal in meals) meal.recipe]);
      ref.read(plannerProvider.notifier).replaceAll({
        for (final meal in meals) meal.day: {meal.slot: meal.recipe.id},
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.planGenerated)),
      );
    } on ApiException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.apiUnreachable)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final recipes = ref.watch(recipesProvider);
    final plan = ref.watch(plannerProvider);
    // Live API mode: pull the plan from the server and restore recipes.
    ref.watch(plannerSyncProvider);
    final dayPlan = plan[_selectedDay] ?? const {};

    final meals = [
      ('breakfast', l10n.breakfast),
      ('lunch', l10n.lunch),
      ('dinner', l10n.dinner),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              top: AppSpacing.md,
              bottom: context.isDesktopLayout ? AppSpacing.xxl : 110,
            ),
            child: ContentConstraint(
              maxWidth: 820,
              horizontalPadding: context.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppPageHeader(
                    title: l10n.plannerTitle,
                    subtitle: l10n.plannerSubtitle,
                    showBack: false,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      for (var day = 0; day < 7; day++) ...[
                        Expanded(
                          child: _DayCell(
                            date: _weekStart.add(Duration(days: day)),
                            locale: locale,
                            selected: _selectedDay == day,
                            onTap: () => setState(() => _selectedDay = day),
                          ),
                        ),
                        if (day != 6) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  for (final meal in meals) ...[
                    Row(
                      children: [
                        Text(
                          meal.$2.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const Spacer(),
                        if (dayPlan[meal.$1] != null)
                          AppIconButton(
                            icon: Icons.close_rounded,
                            size: 34,
                            tooltip: l10n.removeMeal,
                            onPressed: () => ref
                                .read(plannerProvider.notifier)
                                .removeMeal(_selectedDay, meal.$1),
                          ),
                        AppIconButton(
                          icon: Icons.add_rounded,
                          size: 34,
                          tooltip: l10n.addMeal,
                          onPressed: () => _showAddMeal(meal.$1),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MealSlot(
                      recipe: _recipeById(recipes, dayPlan[meal.$1]),
                      addLabel: l10n.addMeal,
                      onAdd: () => _showAddMeal(meal.$1),
                      onTapRecipe: (recipe) =>
                          context.push('/recipe/${recipe.id}'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  AppPrimaryButton(
                    label: l10n.generatePlan,
                    icon: Icons.auto_awesome,
                    onPressed: _generatePlan,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final String locale;
  final bool selected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.locale,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final weekday = DateFormat.E(locale).format(date);
    return Material(
      color: selected ? AppColors.accent : AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.borderSoft,
            ),
          ),
          child: Column(
            children: [
              Text(
                weekday,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.sans,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.black : AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${date.day}',
                style: TextStyle(
                  fontFamily: AppTypography.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.black : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MealSlot extends StatelessWidget {
  final Recipe? recipe;
  final String addLabel;
  final VoidCallback onAdd;
  final void Function(Recipe) onTapRecipe;

  const _MealSlot({
    required this.recipe,
    required this.addLabel,
    required this.onAdd,
    required this.onTapRecipe,
  });

  @override
  Widget build(BuildContext context) {
    if (recipe != null) {
      return RecipeMiniTile(
        recipe: recipe!,
        onTap: () => onTapRecipe(recipe!),
      );
    }

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_circle_outline_rounded,
                size: 19,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                addLabel,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
