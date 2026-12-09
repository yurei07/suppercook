// Shopping module: smart shopping list endpoints.

import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { CurrentUser } from '../auth/current-user.decorator';
import {
  AddFromRecipeDto,
  AddShoppingItemDto,
  ToggleShoppingItemDto,
} from './shopping.dto';
import { ShoppingService } from './shopping.service';

// Smart shopping list: CRUD, add missing ingredients from a recipe, toggle/clear.
@Controller('shopping')
export class ShoppingController {
  constructor(private readonly shopping: ShoppingService) {}

  @Get()
  list(@CurrentUser() user: { userId: string }) {
    return this.shopping.list(user.userId);
  }

  @Post('items')
  add(
    @Body() dto: AddShoppingItemDto,
    @CurrentUser() user: { userId: string },
  ) {
    return this.shopping.add(user.userId, dto);
  }

  /** "Add missing to shopping list" button on the recipe screen */
  @Post('from-recipe')
  addFromRecipe(
    @Body() dto: AddFromRecipeDto,
    @CurrentUser() user: { userId: string },
  ) {
    return this.shopping.addFromRecipe(user.userId, dto);
  }

  @Patch('items/:id')
  toggle(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ToggleShoppingItemDto,
    @CurrentUser() user: { userId: string },
  ) {
    return this.shopping.toggle(user.userId, id, dto.checked);
  }

  @Delete('items/:id')
  remove(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() user: { userId: string },
  ) {
    return this.shopping.remove(user.userId, id);
  }

  @Delete('checked')
  @HttpCode(204)
  async clearChecked(@CurrentUser() user: { userId: string }): Promise<void> {
    await this.shopping.clearChecked(user.userId);
  }

  /** Clear the whole shopping list. */
  @Delete()
  @HttpCode(204)
  async clearAll(@CurrentUser() user: { userId: string }): Promise<void> {
    await this.shopping.clearAll(user.userId);
  }
}
