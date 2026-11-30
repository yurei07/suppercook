// DTOs for saved recipes (favorites) and cooked history.

import { IsNotEmptyObject, IsObject, IsString } from 'class-validator';

/** Recipe snapshot for favorites — same Recipe.toJson format as the planner; the server checks the minimum and stores it as is. */
export class SaveRecipeDto {
  @IsObject()
  @IsNotEmptyObject()
  recipe!: Record<string, unknown> & { id?: unknown; title?: unknown };
}

export class CookedDto {
  @IsString()
  recipeId!: string;

  @IsString()
  title!: string;
}
