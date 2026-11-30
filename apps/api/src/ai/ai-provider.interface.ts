// AI layer: shared provider contracts (recognition, recipes, chat).

import { Locale } from '../common/domain.types';
import { RecognitionOutput, GeneratedRecipesOutput, ChatOutput } from './schemas';

/**
 * User context passed into the AI layer.
 * Allergens are handled SEPARATELY from the prompt — filtering is done in code.
 */
export interface AiUserContext {
  userId: string;
  allergens: string[];
  preferences: string[];
  diet?: string;
  /** Response language: EN or DE */
  locale: Locale;
}

export interface RecipeGenerationInput {
  context: AiUserContext;
  /** Inventory in normalized form: name, quantity, unit */
  inventory: Array<{ name: string; quantity: number; unit: string }>;
  /** Extra user request: "something quick?", "vegetarian", etc. */
  request?: string;
}

/** Provider result plus tokens spent (for cost accounting). */
export interface AiResult<T> {
  data: T;
  /** Total request tokens (prompt + completion). Mock returns 0. */
  tokensUsed: number;
}

/** Chat input: user question + inventory as context */
export interface ChatInput {
  message: string;
  inventory: Array<{ name: string; quantity: number; unit: string }>;
  context: {
    locale: Locale;
    allergens: string[];
  };
}

/**
 * Unified AI provider interface.
 * Swap OpenAI for Anthropic (or a custom model) without touching the rest of the code.
 */
export interface AiProvider {
  readonly name: string;

  /** Ingredient recognition from a photo */
  recognizeIngredients(
    imageBase64: string,
    mimeType: string,
    locale: Locale,
  ): Promise<AiResult<RecognitionOutput>>;

  /** Recipe generation strictly from available ingredients */
  generateRecipes(
    input: RecipeGenerationInput,
  ): Promise<AiResult<GeneratedRecipesOutput>>;

  /** Chat: answer to a question, taking the inventory into account */
  chat(input: ChatInput): Promise<AiResult<ChatOutput>>;
}
