// Ingredient name → emoji lookup for pantry cards (EN/DE/RU/ES/FR keywords).
import '../data/models/ingredient.dart';

/// Keywords (EN/DE/RU/ES/FR) → emoji. Order matters: specific cases
/// (butter, salmon) must come before generic ones (fat, fish).
const _emojiTable = <String, List<String>>{
  '🥚': ['egg', 'ei', 'oeuf', 'œuf', 'huevo', 'яйц'],
  '🥛': ['milk', 'milch', 'lait', 'leche', 'молок', 'cream', 'sahne', 'crema', 'сливк'],
  '🧀': ['cheese', 'käse', 'fromage', 'queso', 'сыр', 'feta', 'parmesan', 'mozzarella'],
  '🧈': ['butter', 'beurre', 'mantequilla', 'маргарин', 'масло сливоч'],
  '🥜': ['peanut', 'erdnuss', 'cacahuete', 'арахис'],
  '🌰': ['nut', 'nuss', 'noix', 'nuez', 'орех', 'hazelnut', 'walnut'],
  '🍅': ['tomato', 'tomate', 'помидор', 'томат', 'ketchup'],
  '🧅': ['onion', 'zwiebel', 'oignon', 'cebolla', 'лук'],
  '🧄': ['garlic', 'knoblauch', 'ail', 'ajo', 'чеснок'],
  '🥕': ['carrot', 'karotte', 'carotte', 'zanahoria', 'морков'],
  '🥔': ['potato', 'kartoffel', 'pomme de terre', 'patata', 'картоф', 'картош'],
  '🥒': ['cucumber', 'gurke', 'concombre', 'pepino', 'огурц', 'zucchini', 'courgette', 'кабач', 'цуккин'],
  '🫑': ['paprika', 'poivron', 'pimiento', 'болгарск', 'bell pepper'],
  '🌶️': ['chili', 'pepper', 'перец', 'pfeffer'],
  '🍄': ['mushroom', 'pilz', 'champignon', 'seta', 'гриб'],
  '🥦': ['broccoli', 'брокколи'],
  '🌽': ['corn', 'mais', 'кукуруз'],
  '🍞': ['bread', 'brot', 'pain', 'pan', 'хлеб', 'toast', 'baguette', 'ciabatta'],
  '🥐': ['croissant'],
  '🥨': ['pretzel', 'brezel', 'крендел'],
  '🐟': ['salmon', 'lachs', 'saumon', 'salmón', 'лосось', 'сёмга', 'семга', 'tuna', 'thunfisch', 'тунец', 'fish', 'fisch', 'poisson', 'pescado', 'рыб'],
  '🦐': ['shrimp', 'garnelen', 'crevette', 'gamba', 'креветк'],
  '🍗': ['chicken', 'hähnchen', 'hähnchen', 'haehnchen', 'poulet', 'pollo', 'куриц', 'turkey', 'pute', 'индейк'],
  '🥩': ['meat', 'fleisch', 'viande', 'carne', 'мясо', 'beef', 'rind', 'говядин', 'steak', 'lamb', 'lamm', 'баранин', 'pork', 'schwein', 'свинин'],
  '🥓': ['bacon', 'speck', 'бекон', 'pancetta'],
  '🌭': ['sausage', 'wurst', 'saucisse', 'salchicha', 'колбас', 'hot dog'],
  '🍚': ['rice', 'reis', 'ris', 'arroz', 'рис', 'buckwheat', 'buchweizen', 'гречк'],
  '🍝': ['pasta', 'nudeln', 'pâtes', 'макарон', 'спагетти', 'spaghetti', 'noodle'],
  '🍕': ['pizza'],
  '🍲': ['soup', 'suppe', 'soupe', 'sopa', 'суп', 'broth', 'brühe', 'бульон', 'stew', 'eintopf', 'рагу'],
  '🥗': ['salad', 'salat', 'ensalada', 'салат'],
  '🥑': ['avocado', 'авокадо'],
  '🍋': ['lemon', 'zitrone', 'citron', 'limón', 'лимон', 'lime'],
  '🍌': ['banana', 'banane', 'plátano', 'банан'],
  '🍎': ['apple', 'apfel', 'pomme', 'manzana', 'яблок'],
  '🍓': ['berry', 'beere', 'fraise', 'fresa', 'ягод', 'клубн', 'малин', 'черник'],
  '🍇': ['grape', 'traube', 'raisin', 'uva', 'виноград'],
  '🍊': ['orange', 'apfelsine', 'апельсин', 'mandarin', 'мандарин'],
  '🍑': ['peach', 'pfirsich', 'pêche', 'durazno', 'персик'],
  '🍐': ['pear', 'birne', 'poire', 'pera', 'груш'],
  '💧': ['water', 'wasser', 'eau', 'agua', 'вода'],
  '🫒': ['olive', 'оливк', 'маслин'],
  '🌾': ['flour', 'mehl', 'farine', 'harina', 'мука', 'oat', 'hafer', 'avoine', 'овс', 'cereal', 'grain'],
  '🧂': ['salt', 'salz', 'sel', 'соль', 'sea salt'],
  '🍯': ['honey', 'honig', 'miel', 'мёд', 'мед ', 'мед', 'jam', 'marmelade', 'джем', 'варень', 'syrup', 'sirup', 'сироп'],
  '🥣': ['yogurt', 'joghurt', 'yogur', 'йогурт', 'sour cream', 'crema agria', 'сметан'],
  '🫘': ['chickpea', 'kichererbse', 'garbanzo', 'нут', 'bean', 'bohne', 'feijão', 'фасол', 'боб', 'lentil', 'linsen', 'чечев'],
  '🌿': ['parsley', 'petersilie', 'petersilie', 'петрушк', 'basil', 'basilikum', 'basilic', 'базилик', 'cilantro', 'koriander', 'кинза', 'dill', 'укроп', 'mint', 'minze', 'мята', 'herb', 'kraut', 'зелень', 'arugula', 'rucola', 'рукол'],
  '🥬': ['spinach', 'spinat', 'épinard', 'espinaca', 'шпинат', 'lettuce', 'капуст', 'cabbage', 'salad leaf'],
  '🎃': ['pumpkin', 'kürbis', 'citrouille', 'калабаса', 'тыкв'],
  '☕': ['coffee', 'kaffee', 'café', 'кофе'],
  '🍵': ['tea', 'tee', 'thé', 'té', 'чай'],
  '🧃': ['juice', 'saft', 'jugo', 'сок'],
  '🍷': ['wine', 'wein', 'vin', 'вино'],
  '🍫': ['chocolate', 'schokolade', 'chocolat', 'chocolate', 'шоколад', 'cocoa', 'kakao', 'какао'],
  '🍪': ['cookie', 'keks', 'biscuit', 'galleta', 'печень'],
  '🥄': ['sugar', 'zucker', 'sucre', 'azúcar', 'сахар', 'baking powder', 'backpulver', 'разрыхлит', 'vanilla', 'vanille', 'ванил'],
  '🫙': ['sauce', 'соус', 'mayo', 'майонез', 'mustard', 'senf', 'горчиц', 'ketchup'],
  '🥫': ['tomato paste', 'passata', 'томатная паста', 'canned', 'консерв'],
};

String ingredientEmojiByName(String name) {
  final lower = ' $name '.toLowerCase();
  for (final entry in _emojiTable.entries) {
    for (final keyword in entry.value) {
      if (lower.contains(keyword)) return entry.key;
    }
  }
  return '🍽️';
}

extension IngredientEmoji on Ingredient {
  /// Emoji for a name (checks EN and DE variants).
  String get emoji =>
      ingredientEmojiByName('${name.en} ${name.de}');
}
