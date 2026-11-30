// One weekly-plan slot: day, meal and full recipe snapshot.
import 'recipe.dart';

/// One weekly-plan slot from the server: day + meal + recipe snapshot.
class PlannedMealSlot {
  final int day; // 0..6, Monday = 0
  final String slot; // breakfast | lunch | dinner
  final Recipe recipe;

  const PlannedMealSlot({
    required this.day,
    required this.slot,
    required this.recipe,
  });
}
