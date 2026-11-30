// DTO for the POST /chat endpoint.

import { IsArray, IsIn, IsOptional, IsString, MaxLength } from 'class-validator';

/** POST /chat — a question to the AI assistant */
export class ChatDto {
  @IsString()
  @MaxLength(1000)
  message!: string;

  @IsOptional()
  @IsIn(['en', 'de'])
  locale?: 'en' | 'de';

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  @MaxLength(64, { each: true })
  allergens?: string[];
}
