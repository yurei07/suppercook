// Cooking stats: cooked counter and history with server reconciliation.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../core/preferences.dart';
import '../models/cooked_entry.dart';
import 'api_providers.dart';
import 'data_source_provider.dart';

final recipesCookedProvider = NotifierProvider<RecipesCookedNotifier, int>(
  RecipesCookedNotifier.new,
);

class RecipesCookedNotifier extends Notifier<int> {
  @override
  int build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getInt(recipesCookedKey) ?? 0;
  }

  Future<void> increment({String? recipeId, String? title}) async {
    state = state + 1;
    await ref
        .read(sharedPreferencesProvider)
        .setInt(recipesCookedKey, state);

    // Live API mode: record the cooking in the server history.
    if (recipeId != null &&
        ref.read(dataSourceProvider) == DataSource.api) {
      try {
        await ref
            .read(apiRepositoryProvider)
            .markCooked(recipeId: recipeId, title: title ?? recipeId);
      } catch (_) {
        // Offline — the counter is local; skip the history entry.
      }
    }
  }

  /// The server knows more cookings — adopt its counter.
  Future<void> adoptMax(int serverCount) async {
    if (serverCount <= state) return;
    state = serverCount;
    await ref
        .read(sharedPreferencesProvider)
        .setInt(recipesCookedKey, state);
  }
}

/// Live API mode: reconcile the local counter with the server history.
final cookedSyncProvider = FutureProvider<int>((ref) async {
  final source = ref.watch(dataSourceProvider);
  if (source == DataSource.demo) return ref.watch(recipesCookedProvider);

  final serverCount = await ref.watch(apiRepositoryProvider).fetchCookedCount();
  final local = ref.watch(recipesCookedProvider);
  if (serverCount > local) {
    await ref.read(recipesCookedProvider.notifier).adoptMax(serverCount);
  }
  return serverCount > local ? serverCount : local;
});

/// Cooking history by day. Demo mode has no entries —
/// only the counter exists there.
final cookedHistoryProvider = FutureProvider<List<CookedEntry>>((ref) async {
  final source = ref.watch(dataSourceProvider);
  if (source == DataSource.demo) return const [];
  return ref.watch(apiRepositoryProvider).fetchCookedHistory();
});
