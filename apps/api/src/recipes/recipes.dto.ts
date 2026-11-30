// DTOs for the recipes module: recipe suggestion request.

import {
  IsArray,
  IsIn,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';

/** POST /recipes/suggest — generate recipes from the user's inventory */
export class SuggestRecipesDto {
  @IsOptional()
  @IsString()
  @MaxLength(300)
  request?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  @MaxLength(60, { each: true })
  allergens?: string[];

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  @MaxLength(60, { each: true })
  preferences?: string[];

  @IsOptional()
  @IsIn(['lose_weight', 'maintain', 'gain_weight', 'none'])
  diet?: 'lose_weight' | 'maintain' | 'gain_weight' | 'none';

  /** Response language; defaults to English. */
  @IsOptional()
  @IsIn(['en', 'de'])
  locale?: 'en' | 'de';
}
