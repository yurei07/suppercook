// AI layer: OpenAI provider — structured output, vision, retry on transient errors.

import { Injectable, Logger } from '@nestjs/common';
import { Locale } from '../common/domain.types';
import {
  AiProvider,
  AiResult,
  ChatInput,
  RecipeGenerationInput,
} from './ai-provider.interface';
import {
  GeneratedRecipesOutput,
  RecognitionOutput,
  ChatOutput,
  chatSchema,
  generatedRecipesSchema,
  recognitionSchema,
} from './schemas';
import {
  CHAT_SYSTEM_PROMPT,
  RECIPE_SYSTEM_PROMPT,
  RECOGNITION_SYSTEM_PROMPT,
} from './prompts';

/**
 * Provider on the OpenAI API (gpt-4o-mini by default).
 *
 * Uses:
 * - Structured Output (response_format: json_schema) — the response is validated with zod;
 * - vision for photo recognition;
 * - retry with a delay on 429/5xx.
 */
@Injectable()
export class OpenAiProvider implements AiProvider {
  readonly name = 'openai';
  private readonly log = new Logger(OpenAiProvider.name);

  private readonly apiKey: string;
  private readonly model: string;
  private readonly baseUrl = 'https://api.openai.com/v1';

  constructor() {
    this.apiKey = process.env.OPENAI_API_KEY ?? '';
    this.model = process.env.OPENAI_MODEL ?? 'gpt-4o-mini';
  }

  get isConfigured(): boolean {
    return this.apiKey.length > 0;
  }

  async recognizeIngredients(
    imageBase64: string,
    mimeType: string,
    locale: Locale,
  ): Promise<AiResult<RecognitionOutput>> {
    const language = this.languageName(locale);
    const raw = await this.requestJson(
      [
        {
          role: 'system',
          content: RECOGNITION_SYSTEM_PROMPT,
        },
        {
          role: 'user',
          content: [
            {
              type: 'text',
              text: `Recognize the food products in this photo. Return names in the language: ${language}.`,
            },
            {
              type: 'image_url',
              image_url: { url: `data:${mimeType};base64,${imageBase64}` },
            },
          ],
        },
      ],
      recognitionSchema,
    );
    return raw;
  }

  async generateRecipes(
    input: RecipeGenerationInput,
  ): Promise<AiResult<GeneratedRecipesOutput>> {
    const inventoryText = input.inventory
      .map((i) => `- ${i.name}: ${i.quantity} ${i.unit}`)
      .join('\n');

    const allergensText = input.context.allergens.length
      ? `\nThe user is ALLERGIC to: ${input.context.allergens.join(', ')}. These products are FORBIDDEN in recipes.`
      : '';

    const prefsText = input.context.preferences.length
      ? `\nPreferences: ${input.context.preferences.join(', ')}.`
      : '';

    const requestText = input.request ? `\nAdditional request: ${input.request}` : '';
    const language = this.languageName(input.context.locale);

    return this.requestJson(
      [
        { role: 'system', content: RECIPE_SYSTEM_PROMPT },
        {
          role: 'user',
          content: `User inventory:\n${inventoryText}${allergensText}${prefsText}${requestText}\n\nSuggest 3 recipes. Return all text fields in the language: ${language}.`,
        },
      ],
      generatedRecipesSchema,
    );
  }

  async chat(input: ChatInput): Promise<AiResult<ChatOutput>> {
    const inventoryText = input.inventory.length
      ? input.inventory.map((i) => `- ${i.name}: ${i.quantity} ${i.unit}`).join('\n')
      : '(empty)';
    const allergensText = input.context.allergens.length
      ? `\nALLERGY to: ${input.context.allergens.join(', ')} — these products are forbidden in advice.`
      : '';
    const language = this.languageName(input.context.locale);

    return this.requestJson(
      [
        { role: 'system', content: CHAT_SYSTEM_PROMPT },
        {
          role: 'user',
          content: `User inventory:\n${inventoryText}${allergensText}\nResponse language: ${language}.\n\nUser question: ${input.message}`,
        },
      ],
      chatSchema,
    );
  }

  private languageName(locale: Locale): string {
    return locale === 'de' ? 'German (Deutsch)' : 'English';
  }

  /**
   * Common request method with retry and zod validation.
   * Invalid JSON from the model → one retry, then an error.
   * Returns the result plus total tokens from usage.
   */
  private async requestJson<T>(
    messages: unknown[],
    schema: { parse: (data: unknown) => T },
    isRetry = false,
  ): Promise<AiResult<T>> {
    const response = await fetch(`${this.baseUrl}/chat/completions`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${this.apiKey}`,
      },
      body: JSON.stringify({
        model: this.model,
        messages,
        temperature: 0.7,
        response_format: { type: 'json_object' },
      }),
    });

    if (!response.ok) {
      const body = await response.text();
      // Retry only transient errors
      if ((response.status === 429 || response.status >= 500) && !isRetry) {
        await this.delay(1000);
        return this.requestJson(messages, schema, true);
      }
      throw new Error(`OpenAI ${response.status}: ${body.slice(0, 300)}`);
    }

    const data = (await response.json()) as {
      choices: Array<{ message: { content: string } }>;
      usage?: { total_tokens?: number };
    };
    const content = data.choices[0]?.message?.content;
    if (!content) throw new Error('OpenAI: empty response');

    const tokensUsed = data.usage?.total_tokens ?? 0;

    let parsed: unknown;
    try {
      parsed = JSON.parse(content);
    } catch {
      if (!isRetry) {
        // One retry on invalid JSON
        return this.requestJson(messages, schema, true);
      }
      throw new Error('OpenAI: model returned invalid JSON');
    }

    // zod throws if the structure does not match the schema
    return { data: schema.parse(parsed), tokensUsed };
  }

  private delay(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }
}
