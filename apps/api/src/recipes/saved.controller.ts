// Saved recipes (favorites) and cooked history endpoints.

import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  Post,
  Put,
} from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import { CookedDto, SaveRecipeDto } from './saved.dto';
import { SavedRecipesService } from './saved.service';

// Saved recipes (favorites) and cooked history.
@Controller('recipes')
export class SavedRecipesController {
  constructor(private readonly saved: SavedRecipesService) {}

  @Get('saved')
  listSaved(@CurrentUser() user: { userId: string }) {
    return this.saved.listSaved(user.userId);
  }

  /** Save a recipe (favorite); the snapshot is stored whole. */
  @Put('saved/:recipeId')
  async save(
    @Param('recipeId') recipeId: string,
    @Body() dto: SaveRecipeDto,
    @CurrentUser() user: { userId: string },
  ): Promise<void> {
    await this.saved.save(user.userId, { recipe: { ...dto.recipe, id: recipeId } });
  }

  @Delete('saved/:recipeId')
  @HttpCode(204)
  async unsave(
    @Param('recipeId') recipeId: string,
    @CurrentUser() user: { userId: string },
  ): Promise<void> {
    await this.saved.unsave(user.userId, recipeId);
  }

  @Get('cooked')
  cookedHistory(@CurrentUser() user: { userId: string }) {
    return this.saved.cookedHistory(user.userId);
  }

  /** Record a cooking event in the history. */
  @Post('cooked')
  @HttpCode(201)
  async markCooked(
    @Body() dto: CookedDto,
    @CurrentUser() user: { userId: string },
  ): Promise<void> {
    await this.saved.markCooked(user.userId, dto);
  }
}
