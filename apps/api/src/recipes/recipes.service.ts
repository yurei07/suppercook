// Recipes module: orchestrates inventory → AI → missing-ingredient calculation.

import { Injectable, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { AiService } from '../ai/ai.service';
import { Recipe, RecipeIngredient, Unit } from '../common/domain.types';
import { pickRecipeImage } from '../common/recipe-images';
import { normalizeIngredientName, toGrams } from '../common/units';
import { InventoryService } from '../inventory/inventory.service';
import { SuggestRecipesDto } from './recipes.dto';

// Recipes service: orchestrates inventory → AI → missing-ingredient calculation.
@Injectable()
export class RecipesService {
  private readonly log = new Logger(RecipesService.name);

  constructor(
    private readonly ai: AiService,
    private readonly inventory: InventoryService,
  ) {}

  /** Generates recipes from the user's current inventory, marks missing ingredients, and returns tokens used (for quota accounting). */
  async suggest(
    userId: string,
    dto: SuggestRecipesDto,
  ): Promise<{ recipes: Recipe[]; tokensUsed: number }> {
    const inventory = await this.inventory.list(userId);

    const input = {
      context: {
        userId,
        allergens: dto.allergens ?? [],
        preferences: dto.preferences ?? [],
        diet: dto.diet,
        locale: dto.locale ?? 'en',
      },
      inventory: inventory.map((i) => ({
        name: i.name,
        quantity: i.quantity,
        unit: i.unit,
      })),
      request: dto.request,
    };

    const { data, tokensUsed } = await this.ai.generateRecipes(input);

    // Compute missing ingredients on the server — the AI is unreliable at this
    return {
      recipes: data.recipes.map((r, index) => this.withMissing(r, inventory, index)),
      tokensUsed,
    };
  }

  /** Flags ingredients the user lacks (have) and builds the missingIngredients list for the UI; comparison is in grams, pcs converted by average weight. */
  private withMissing(
    generated: Parameters<typeof this.toRecipe>[0],
    inventory: Array<{ name: string; quantity: number; unit: Unit }>,
    imageIndex: number,
  ): Recipe {
    const recipe = this.toRecipe(generated, imageIndex);
    const missing: string[] = [];

    for (const ing of recipe.ingredients) {
      const haveItem = inventory.find((i) => i.name === normalizeIngredientName(ing.name));
      if (!haveItem) {
        ing.have = false;
        missing.push(`${ing.name} (${ing.quantity} ${ing.unit})`);
        continue;
      }
      const haveGrams = toGrams(haveItem.name, haveItem.quantity, haveItem.unit);
      const needGrams = ing.quantity;
      ing.have = haveGrams >= needGrams;
      if (!ing.have) {
        const diff = Math.round(needGrams - haveGrams);
        missing.push(`${ing.name} (не хватает ${diff} ${ing.unit})`);
      }
    }

    return { ...recipe, missingIngredients: missing };
  }

  private toRecipe(
    generated: {
      title: string;
      description: string;
      servings: number;
      timeMinutes: number;
      difficulty: 'easy' | 'medium' | 'hard';
      ingredients: Array<{ name: string; quantity: number; unit: 'g' | 'ml' }>;
      steps: string[];
      nutrition: { kcal: number; protein: number; carbs: number; fat: number };
      tags: string[];
    },
    imageIndex: number,
  ): Recipe {
    const ingredients: RecipeIngredient[] = generated.ingredients.map((i) => ({
      name: normalizeIngredientName(i.name),
      quantity: i.quantity,
      unit: i.unit,
    }));

    return {
      id: randomUUID(),
      title: generated.title,
      description: generated.description,
      image: pickRecipeImage(generated.title, generated.tags, imageIndex),
      servings: generated.servings,
      timeMinutes: generated.timeMinutes,
      difficulty: generated.difficulty,
      ingredients,
      steps: generated.steps,
      nutrition: generated.nutrition,
      tags: generated.tags,
      missingIngredients: [],
    };
  }
}
