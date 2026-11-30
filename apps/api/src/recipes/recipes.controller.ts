// Recipes module: AI recipe suggestion endpoint.

import { Body, Controller, Post } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { QuotaService } from '../ai/quota.service';
import { CurrentUser } from '../auth/current-user.decorator';
import { SuggestRecipesDto } from './recipes.dto';
import { RecipesService } from './recipes.service';

// Recipe generation is an expensive AI call.
const AI_THROTTLE = { default: { limit: 10, ttl: 60_000 } };

@Controller('recipes')
export class RecipesController {
  constructor(
    private readonly recipes: RecipesService,
    private readonly quota: QuotaService,
  ) {}

  /** POST /recipes/suggest — "what can I cook?"; returns 3 recipes flagged with missing ingredients. */
  @Post('suggest')
  @Throttle(AI_THROTTLE)
  async suggest(
    @Body() dto: SuggestRecipesDto,
    @CurrentUser() user: { userId: string },
  ) {
    // Check the limit before the call; record tokens after the fact
    await this.quota.assertWithinLimit(user.userId);
    const { recipes, tokensUsed } = await this.recipes.suggest(user.userId, dto);
    await this.quota.recordUsage(user.userId, tokensUsed);
    return recipes;
  }
}
