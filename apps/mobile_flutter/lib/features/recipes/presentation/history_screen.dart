// Cooking history screen: daily cooked entries from the server.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/extensions.dart';
import '../../../data/models/cooked_entry.dart';
import '../../../data/providers/stats_provider.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_states.dart';

/// Cooking history: entries by day (Live API mode).
/// Demo mode has no server entries — an empty state is shown.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final history = ref.watch(cookedHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: history.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
            error: (error, _) => AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: l10n.historyTitle,
              body: l10n.apiUnreachable,
              actionLabel: l10n.back,
              onAction: () => context.pop(),
            ),
            data: (entries) {
              if (entries.isEmpty) {
                return AppEmptyState(
                  icon: Icons.history_rounded,
                  title: l10n.historyTitle,
                  body: l10n.historyEmpty,
                  actionLabel: l10n.back,
                  onAction: () => context.pop(),
                );
              }
              return SingleChildScrollView(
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
                        title: l10n.historyTitle,
                        subtitle: l10n.historySubtitle,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (final group in _groupByDay(entries, locale)) ...[
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: Text(
                            DateFormat.yMMMd(locale.toLanguageTag())
                                .format(group.day),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                        AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.xs,
                          ),
                          child: Column(
                            children: [
                              for (final entry in group.entries) ...[
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                    Icons.restaurant_rounded,
                                    color: AppColors.accent,
                                    size: 20,
                                  ),
                                  title: Text(
                                    entry.title.isEmpty
                                        ? entry.recipeId
                                        : entry.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          color: AppColors.textPrimary,
                                        ),
                                  ),
                                  onTap: () => context.push(
                                    '/recipe/${entry.recipeId}',
                                  ),
                                ),
                                if (entry != group.entries.last)
                                  const Divider(height: 1),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<_DayGroup> _groupByDay(List<CookedEntry> entries, Locale locale) {
    final groups = <DateTime, List<CookedEntry>>{};
    for (final entry in entries) {
      final day = DateTime(
        entry.cookedAt.year,
        entry.cookedAt.month,
        entry.cookedAt.day,
      );
      groups.putIfAbsent(day, () => []).add(entry);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final day in days) _DayGroup(day: day, entries: groups[day]!),
    ];
  }
}

class _DayGroup {
  final DateTime day;
  final List<CookedEntry> entries;

  const _DayGroup({required this.day, required this.entries});
}
