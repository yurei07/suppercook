import 'package:shared_preferences/shared_preferences.dart';

const onboardingCompleteKey = 'onboarding_complete';
const userNameKey = 'user_name';
const dietKey = 'user_diet';
const allergiesKey = 'user_allergies';
const goalKey = 'user_goal';
const calorieTargetKey = 'user_calorie_target';
const recipesCookedKey = 'recipes_cooked';
const dataSourceKey = 'data_source';
const skillKey = 'user_skill';
const householdKey = 'user_household';
const dislikesKey = 'user_dislikes';
const cuisinesKey = 'user_cuisines';
const authTokenKey = 'auth_token';
const authUserIdKey = 'auth_user_id';
const authEmailKey = 'auth_email';

bool isOnboardingComplete(SharedPreferences prefs) =>
    prefs.getBool(onboardingCompleteKey) ?? false;

Future<void> markOnboardingComplete(SharedPreferences prefs) =>
    prefs.setBool(onboardingCompleteKey, true);

String? readUserName(SharedPreferences prefs) => prefs.getString(userNameKey);

String readDiet(SharedPreferences prefs) => prefs.getString(dietKey) ?? 'omnivore';

List<String> readAllergies(SharedPreferences prefs) =>
    prefs.getStringList(allergiesKey) ?? const [];

String readGoal(SharedPreferences prefs) => prefs.getString(goalKey) ?? 'maintain';

int readCalorieTarget(SharedPreferences prefs) =>
    prefs.getInt(calorieTargetKey) ?? 2000;

String readSkill(SharedPreferences prefs) =>
    prefs.getString(skillKey) ?? 'intermediate';

int readHousehold(SharedPreferences prefs) =>
    prefs.getInt(householdKey) ?? 2;

List<String> readDislikes(SharedPreferences prefs) =>
    prefs.getStringList(dislikesKey) ?? const [];

List<String> readCuisines(SharedPreferences prefs) =>
    prefs.getStringList(cuisinesKey) ?? const [];

String? readAuthToken(SharedPreferences prefs) => prefs.getString(authTokenKey);

String? readAuthUserId(SharedPreferences prefs) =>
    prefs.getString(authUserIdKey);

String? readAuthEmail(SharedPreferences prefs) => prefs.getString(authEmailKey);
