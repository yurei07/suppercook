// User profile preferences for recipe generation and AI hints.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_providers.dart';
import '../../core/preferences.dart';

class UserProfile {
  final String name;
  final String diet;
  final List<String> allergies;
  final String goal;
  final int calorieTarget;
  /// Kitchen skill: beginner | intermediate | advanced
  final String skill;
  /// How many people we cook for (servings)
  final int household;
  /// Disliked ingredients (never suggest)
  final List<String> dislikes;
  /// Favorite cuisines
  final List<String> cuisines;

  const UserProfile({
    required this.name,
    required this.diet,
    required this.allergies,
    required this.goal,
    required this.calorieTarget,
    this.skill = 'intermediate',
    this.household = 2,
    this.dislikes = const [],
    this.cuisines = const [],
  });

  /// Extra preferences for AI recipe matching (human-readable).
  List<String> preferenceHints() => [
    if (skill != 'intermediate') 'Cooking skill: $skill',
    'Cooks for $household people',
    if (dislikes.isNotEmpty) 'Dislikes: ${dislikes.join(', ')}',
    if (cuisines.isNotEmpty) 'Favorite cuisines: ${cuisines.join(', ')}',
  ];
}

final userProfileProvider = Provider<UserProfile>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return UserProfile(
    name: readUserName(prefs) ?? '',
    diet: readDiet(prefs),
    allergies: readAllergies(prefs),
    goal: readGoal(prefs),
    calorieTarget: readCalorieTarget(prefs),
    skill: readSkill(prefs),
    household: readHousehold(prefs),
    dislikes: readDislikes(prefs),
    cuisines: readCuisines(prefs),
  );
});
