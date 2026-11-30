// Domain types: everything measurable by mass is stored in grams; pcs are only allowed in user inventory and converted to average weights at recipe generation time.

/** Ingredient units */
export type Unit = 'g' | 'ml' | 'pcs';

/** Locales supported by the client */
export type Locale = 'en' | 'de';

/** User inventory item (what is in the fridge) */
export interface InventoryItem {
  id: string;
  /** Product name as entered by the user (normalized) */
  name: string;
  quantity: number;
  unit: Unit;
  /** ISO date added */
  addedAt: string;
  /** Where it came from: manual input or photo recognition */
  source: 'manual' | 'photo';
}

/** Recipe ingredient — always normalized to mass/volume */
export interface RecipeIngredient {
  name: string;
  /** Quantity for all servings of the recipe */
  quantity: number;
  unit: Exclude<Unit, 'pcs'>;
  /** Whether the user has enough (computed when serving the recipe) */
  have?: boolean;
}

export type Difficulty = 'easy' | 'medium' | 'hard';

/** Nutrition per serving */
export interface Nutrition {
  kcal: number;
  protein: number;
  carbs: number;
  fat: number;
}

/** Generated recipe */
export interface Recipe {
  id: string;
  title: string;
  description: string;
  /** Image key for the client (assets/images/food/<image>.jpg) */
  image: string;
  servings: number;
  timeMinutes: number;
  difficulty: Difficulty;
  ingredients: RecipeIngredient[];
  steps: string[];
  nutrition: Nutrition;
  tags: string[];
  /** Ingredients missing from the user's inventory */
  missingIngredients: string[];
}

/** Smart shopping list entry */
export interface ShoppingListItem {
  id: string;
  name: string;
  quantity: number;
  unit: Exclude<Unit, 'pcs'>;
  /** Recipes the entry came from (for deduplication) */
  recipeIds: string[];
  checked: boolean;
}

/** Photo recognition result */
export interface RecognitionResult {
  items: Array<{ name: string; quantity: number; unit: Unit; confidence: number }>;
  /** What the model "sees" overall — for debugging */
  summary: string;
}
