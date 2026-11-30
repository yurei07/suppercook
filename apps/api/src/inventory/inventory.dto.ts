// DTOs for the inventory module: item CRUD and photo recognition input.

import { IsIn, IsNotEmpty, IsNumber, IsOptional, IsString, Max, Min } from 'class-validator';

const UNITS = ['g', 'ml', 'pcs'] as const;

/** POST /inventory — add a product to the inventory */
export class AddInventoryItemDto {
  @IsString()
  @IsNotEmpty()
  name!: string;

  @IsNumber()
  @Min(0.01)
  @Max(100_000)
  quantity!: number;

  @IsIn(UNITS)
  unit!: (typeof UNITS)[number];

  @IsOptional()
  @IsIn(['manual', 'photo'])
  source?: 'manual' | 'photo';
}

/** PATCH /inventory/:id — update quantity/name */
export class UpdateInventoryItemDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  name?: string;

  @IsOptional()
  @IsNumber()
  @Min(0.01)
  @Max(100_000)
  quantity?: number;

  @IsOptional()
  @IsIn(UNITS)
  unit?: (typeof UNITS)[number];
}

/** POST /inventory/recognize — photo recognition */
export class RecognizePhotoDto {
  /** base64 without the data: prefix */
  @IsString()
  @IsNotEmpty()
  imageBase64!: string;

  @IsOptional()
  @IsString()
  mimeType?: string;

  /** Language for recognized product names; defaults to English. */
  @IsOptional()
  @IsIn(['en', 'de'])
  locale?: 'en' | 'de';
}
