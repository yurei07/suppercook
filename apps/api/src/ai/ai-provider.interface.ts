import { Locale } from '../common/domain.types';
import { RecognitionOutput, GeneratedRecipesOutput, ChatOutput } from './schemas';

/**
 * Контекст пользователя, передаваемый в AI-слой.
 * allergens обрабатывается ОТДЕЛЬНО от промпта — фильтрация идёт кодом.
 */
export interface AiUserContext {
  userId: string;
  allergens: string[];
  preferences: string[];
  diet?: string;
  /** Язык ответа: EN или DE */
  locale: Locale;
}

export interface RecipeGenerationInput {
  context: AiUserContext;
  /** Инвентарь в нормализованном виде: имя, количество, единица */
  inventory: Array<{ name: string; quantity: number; unit: string }>;
  /** Дополнительный запрос пользователя: "что быстро?", "вегетарианское" и т.п. */
  request?: string;
}

/** Результат провайдера + израсходованные токены (для учёта себестоимости). */
export interface AiResult<T> {
  data: T;
  /** Суммарные токены запроса (prompt + completion). Mock отдаёт 0. */
  tokensUsed: number;
}

/** Вход чата: вопрос пользователя + инвентарь как контекст */
export interface ChatInput {
  message: string;
  inventory: Array<{ name: string; quantity: number; unit: string }>;
  context: {
    locale: Locale;
    allergens: string[];
  };
}

/**
 * Единый интерфейс AI-провайдера.
 * Меняем OpenAI на Anthropic (или на свою модель) — не трогая остальной код.
 */
export interface AiProvider {
  readonly name: string;

  /** Распознавание ингредиентов на фотографии */
  recognizeIngredients(
    imageBase64: string,
    mimeType: string,
    locale: Locale,
  ): Promise<AiResult<RecognitionOutput>>;

  /** Генерация рецептов строго из имеющихся ингредиентов */
  generateRecipes(
    input: RecipeGenerationInput,
  ): Promise<AiResult<GeneratedRecipesOutput>>;

  /** Чат: ответ на вопрос с учётом инвентаря */
  chat(input: ChatInput): Promise<AiResult<ChatOutput>>;
}
