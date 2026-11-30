// DTOs for the shopping module: manual items and recipe import.

import {
  IsArray,
  IsBoolean,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  Min,
} from 'class-validator';

/** POST /shopping/items — add a list item manually */
export class AddShoppingItemDto {
  @IsString()
  @IsNotEmpty()
  name!: string;

  @IsNumber()
  @Min(0.01)
  @Max(100_000)
  quantity!: number;

  @IsIn(['g', 'ml'])
  unit!: 'g' | 'ml';
}

/** PATCH /shopping/items/:id — mark checked/unchecked */
export class ToggleShoppingItemDto {
  @IsBoolean()
  checked!: boolean;
}

/** POST /shopping/from-recipe — add MISSING ingredients from a recipe to the list */
export class AddFromRecipeDto {
  @IsArray()
  @IsString({ each: true })
  @IsNotEmpty({ each: true })
  missingIngredients!: string[];

  @IsOptional()
  @IsString()
  recipeId?: string;
}
