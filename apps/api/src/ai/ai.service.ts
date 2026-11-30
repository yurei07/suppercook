// AI layer: orchestrator — provider selection, caching, logging, allergen filtering.

import { Injectable, Logger, Optional } from '@nestjs/common';
import { Locale } from '../common/domain.types';
import {
  AiProvider,
  AiResult,
  ChatInput,
  RecipeGenerationInput,
} from './ai-provider.interface';
import { MockAiProvider } from './mock.provider';
import { OpenAiProvider } from './openai.provider';
import {
  ChatOutput,
  GeneratedRecipesOutput,
  RecognitionOutput,
} from './schemas';

/**
 * AI layer orchestrator.
 *
 * Responsible for:
 * 1. Provider selection (AI_PROVIDER=openai|mock, with fallback to mock).
 * 2. Caching repeated requests (cost saving).
 * 3. Logging and tracing (what was asked, how much it cost — tokens).
 * 4. SAFETY: allergen filtering IN CODE, after generation.
 */
@Injectable()
export class AiService {
  private readonly log = new Logger(AiService.name);
  private readonly cache = new Map<
    string,
    { value: GeneratedRecipesOutput; expiresAt: number }
  >();
  private readonly CACHE_TTL_MS = 30 * 60 * 1000; // 30 minutes

  private readonly provider: AiProvider;

  constructor(
    private readonly mock: MockAiProvider,
    @Optional() private readonly openai?: OpenAiProvider,
  ) {
    const configured = process.env.AI_PROVIDER ?? 'mock';
    if (configured === 'openai' && openai?.isConfigured) {
      this.provider = openai;
      this.log.log('AI provider: openai');
    } else {
      this.provider = mock;
      if (configured === 'openai') {
        this.log.warn('OPENAI_API_KEY not set — using the mock provider');
      } else {
        this.log.log('AI provider: mock (no API key)');
      }
    }
  }

  get providerName(): string {
    return this.provider.name;
  }

  async recognizeIngredients(
    imageBase64: string,
    mimeType = 'image/jpeg',
    locale: Locale = 'en',
  ): Promise<AiResult<RecognitionOutput>> {
    const started = Date.now();
    try {
      const { data, tokensUsed } = await this.provider.recognizeIngredients(
        imageBase64,
        mimeType,
        locale,
      );
      this.log.log(
        `recognize: ${data.items.length} items in ${Date.now() - started}ms, ${tokensUsed} tokens (${this.provider.name})`,
      );
      return { data, tokensUsed };
    } catch (error) {
      this.errorLog('recognize', error);
      // Fallback to mock so the user never sees the error
      const { data } = await this.mock.recognizeIngredients(
        imageBase64,
        mimeType,
        locale,
      );
      return { data, tokensUsed: 0 };
    }
  }

  async generateRecipes(
    input: RecipeGenerationInput,
  ): Promise<AiResult<GeneratedRecipesOutput>> {
    const cacheKey = this.buildCacheKey(input);
    const cached = this.cache.get(cacheKey);
    if (cached && cached.expiresAt > Date.now()) {
      this.log.log('generate: served from cache (0 tokens)');
      return { data: cached.value, tokensUsed: 0 };
    }

    const started = Date.now();
    let result: GeneratedRecipesOutput;
    let tokensUsed: number;
    try {
      const response = await this.provider.generateRecipes(input);
      result = response.data;
      tokensUsed = response.tokensUsed;
    } catch (error) {
      this.errorLog('generate', error);
      const fallback = await this.mock.generateRecipes(input);
      result = fallback.data;
      tokensUsed = 0;
    }

    // Main defense against allergen risk: filtering is done in CODE, not by
    // prompt — a prompt can be talked around, code cannot.
    result = this.filterAllergens(result, input.context.allergens);

    this.cache.set(cacheKey, { value: result, expiresAt: Date.now() + this.CACHE_TTL_MS });
    this.pruneCache();

    this.log.log(`generate: ${result.recipes.length} recipes in ${Date.now() - started}ms, ${tokensUsed} tokens (${this.provider.name})`);
    return { data: result, tokensUsed };
  }

  /** Chat: answers questions with inventory context. Falls back to mock. */
  async chat(input: ChatInput): Promise<AiResult<ChatOutput>> {
    const started = Date.now();
    try {
      const { data, tokensUsed } = await this.provider.chat(input);
      this.log.log(
        `chat: ${data.answer.length} chars in ${Date.now() - started}ms, ${tokensUsed} tokens (${this.provider.name})`,
      );
      return { data, tokensUsed };
    } catch (error) {
      this.errorLog('chat', error);
      const { data } = await this.mock.chat(input);
      return { data, tokensUsed: 0 };
    }
  }

  /**
   * Removes allergen ingredients from recipes.
   * If fewer than 2 ingredients remain after filtering, the recipe is dropped.
   */
  private filterAllergens(
    result: GeneratedRecipesOutput,
    allergens: string[],
  ): GeneratedRecipesOutput {
    if (allergens.length === 0) return result;
    const lower = allergens.map((a) => a.toLowerCase());

    const filtered = result.recipes
      .map((recipe) => ({
        ...recipe,
        ingredients: recipe.ingredients.filter(
          (ing) => !lower.some((a) => ing.name.toLowerCase().includes(a)),
        ),
      }))
      .filter((recipe) => recipe.ingredients.length >= 2);

    if (filtered.length < result.recipes.length) {
      this.log.warn(
        `Allergen filtering: dropped ${result.recipes.length - filtered.length} recipes`,
      );
    }

    return { recipes: filtered };
  }

  private buildCacheKey(input: RecipeGenerationInput): string {
    const inv = input.inventory
      .map((i) => `${i.name}:${i.quantity}:${i.unit}`)
      .sort()
      .join(',');
    return `${input.context.locale}|${input.context.diet ?? ''}|${input.context.allergens.join(',')}|${input.context.preferences.join(',')}|${input.request ?? ''}|${inv}`;
  }

  private pruneCache(): void {
    const now = Date.now();
    for (const [key, entry] of this.cache) {
      if (entry.expiresAt <= now) this.cache.delete(key);
    }
    // Guard against unbounded growth
    if (this.cache.size > 500) {
      const firstKey = this.cache.keys().next().value;
      if (firstKey) this.cache.delete(firstKey);
    }
  }

  private errorLog(op: string, error: unknown): void {
    const msg = error instanceof Error ? error.message : String(error);
    this.log.error(`${op}: error (${msg}) → falling back to mock`);
  }
}
