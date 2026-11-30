// Saved (favorite) recipes state with local persistence and server sync.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipe.dart';
import '../storage/app_storage.dart';
import 'api_providers.dart';
import 'data_source_provider.dart';
import 'recipe_provider.dart';

/// Saved recipes: recipeId → snapshot. Always local; in Live API mode also
/// mirrored to the server (the full recipe survives restarts there).
final savedRecipesProvider =
    NotifierProvider<SavedRecipesNotifier, Map<String, Recipe>>(
      SavedRecipesNotifier.new,
    );

class SavedRecipesNotifier extends Notifier<Map<String, Recipe>> {
  @override
  Map<String, Recipe> build() {
    return ref.watch(appStorageProvider).readSavedRecipes() ?? const {};
  }

  void _persist() =>
      ref.read(appStorageProvider).writeSavedRecipes(state);

  bool isSaved(String recipeId) => state.containsKey(recipeId);

  void toggle(Recipe recipe) {
    if (isSaved(recipe.id)) {
      final updated = {...state}..remove(recipe.id);
      state = updated;
      _persist();
      if (!_live) return;
      unawaited(
        _guard(
          () => ref
              .read(apiRepositoryProvider)
              .unsaveRecipe(recipe.id),
        ),
      );
    } else {
      state = {...state, recipe.id: recipe};
      _persist();
      if (!_live) return;
      unawaited(
        _guard(
          () => ref.read(apiRepositoryProvider).saveRecipe(recipe),
        ),
      );
    }
  }

  /// Server sent favorites (Live API mode) — add locally missing ones,
  /// keep our own edits.
  void mergeFromServer(Map<String, Recipe> recipes) {
    final merged = {...state};
    var changed = false;
    for (final entry in recipes.entries) {
      if (!merged.containsKey(entry.key)) {
        merged[entry.key] = entry.value;
        changed = true;
      }
    }
    if (!changed) return;
    state = merged;
    _persist();
  }

  bool get _live => ref.read(dataSourceProvider) == DataSource.api;

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // Offline — favorites are already saved locally.
    }
  }
}

/// Pulls favorites from the server and restores snapshots into the recipe
/// cache so cards open after a restart.
final savedSyncProvider = FutureProvider<int>((ref) async {
  final source = ref.watch(dataSourceProvider);
  if (source == DataSource.demo) return 0;

  final saved = await ref.watch(apiRepositoryProvider).fetchSavedRecipes();
  ref.read(remoteRecipesProvider.notifier).putAll(saved.values);
  ref.read(savedRecipesProvider.notifier).mergeFromServer(saved);
  return saved.length;
});
