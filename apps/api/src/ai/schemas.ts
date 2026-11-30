// AI layer: zod schemas validating structured model output.

import { z } from 'zod';

/**
 * JSON schemas for Structured Output.
 * The model response is never trusted — it is validated with zod.
 * This guards against hallucinations: an invalid response never reaches the user.
 */

/** Schema of a single ingredient recognized on a photo */
export const recognizedItemSchema = z.object({
  name: z.string().min(1).max(120),
  quantity: z.number().positive().max(100_000),
  unit: z.enum(['g', 'ml', 'pcs']),
  confidence: z.number().min(0).max(1).default(0.8),
});

/** Model response for photo recognition */
export const recognitionSchema = z.object({
  items: z.array(recognizedItemSchema).max(40),
  summary: z.string().max(500).default(''),
});
export type RecognitionOutput = z.infer<typeof recognitionSchema>;

/** Ingredient in a generated recipe */
export const generatedIngredientSchema = z.object({
  name: z.string().min(1).max(120),
  quantity: z.number().positive().max(100_000),
  unit: z.enum(['g', 'ml']),
});

/** Generated recipe — validated as a whole */
export const generatedRecipeSchema = z.object({
  title: z.string().min(3).max(200),
  description: z.string().min(3).max(600),
  servings: z.number().int().min(1).max(12).default(2),
  timeMinutes: z.number().int().min(1).max(600),
  difficulty: z.enum(['easy', 'medium', 'hard']).default('easy'),
  ingredients: z.array(generatedIngredientSchema).min(2).max(25),
  steps: z.array(z.string().min(3).max(800)).min(2).max(20),
  nutrition: z.object({
    kcal: z.number().min(0).max(5000),
    protein: z.number().min(0).max(500),
    carbs: z.number().min(0).max(800),
    fat: z.number().min(0).max(500),
  }),
  tags: z.array(z.string().min(1).max(40)).max(10).default([]),
});

export const generatedRecipesSchema = z.object({
  recipes: z.array(generatedRecipeSchema).min(1).max(5),
});
export type GeneratedRecipesOutput = z.infer<typeof generatedRecipesSchema>;

/** Dish suggestion in a chat response */
export const chatSuggestionSchema = z.object({
  title: z.string().min(1).max(200),
  reason: z.string().max(300).default(''),
});

/** Chat response: text + up to 3 dish suggestions */
export const chatSchema = z.object({
  answer: z.string().min(1).max(2000),
  suggestions: z.array(chatSuggestionSchema).max(3).default([]),
});
export type ChatOutput = z.infer<typeof chatSchema>;
