// DTOs for the planner module: meal slots, week replacement, week generation.

import {
  ArrayMaxSize,
  IsArray,
  IsIn,
  IsInt,
  IsNotEmpty,
  IsObject,
  IsString,
  Matches,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';

/** ISO date of the Monday the plan week starts on. */
export const WEEK_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

export const MEAL_SLOTS = ['breakfast', 'lunch', 'dinner'] as const;

/** Full recipe snapshot from the client (Recipe.toJson format); the server only checks the minimum and stores it as is. */
export class RecipeSnapshotDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  id!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  title!: string;
}

export class UpsertMealDto {
  @Matches(WEEK_PATTERN, { message: 'week must be YYYY-MM-DD (a Monday)' })
  week!: string;

  @IsInt()
  @Min(0)
  @Max(6)
  day!: number;

  @IsIn(MEAL_SLOTS)
  slot!: string;

  @IsObject()
  @ValidateNested()
  @Type(() => RecipeSnapshotDto)
  recipe!: RecipeSnapshotDto;
}

export class ReplaceWeekDto {
  @Matches(WEEK_PATTERN, { message: 'week must be YYYY-MM-DD (a Monday)' })
  week!: string;

  @IsArray()
  @ArrayMaxSize(21)
  @ValidateNested({ each: true })
  @Type(() => RecipeSnapshotDto)
  meals!: UpsertMealDto[];
}

/** Recipe pool from the client the server builds a balanced week from. */
export class GenerateWeekDto {
  @Matches(WEEK_PATTERN, { message: 'week must be YYYY-MM-DD (a Monday)' })
  week!: string;

  @IsArray()
  @ArrayMaxSize(60)
  @ValidateNested({ each: true })
  @Type(() => RecipeSnapshotDto)
  recipes!: (RecipeSnapshotDto & { tags?: unknown })[];
}
