/// One cooking-history entry: what was cooked and when.
class CookedEntry {
  final String recipeId;
  final String title;
  final DateTime cookedAt;

  const CookedEntry({
    required this.recipeId,
    required this.title,
    required this.cookedAt,
  });
}
