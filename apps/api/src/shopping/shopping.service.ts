// Shopping module: smart shopping list with inventory diff and deduplication.

import { Injectable, NotFoundException } from '@nestjs/common';
import { ShoppingItem as ShoppingItemRow } from '@prisma/client';
import { randomUUID } from 'node:crypto';
import { ShoppingListItem, Unit } from '../common/domain.types';
import { normalizeIngredientName, toGrams } from '../common/units';
import { InventoryService } from '../inventory/inventory.service';
import { PrismaService } from '../prisma/prisma.service';
import { AddFromRecipeDto, AddShoppingItemDto } from './shopping.dto';

// Smart shopping list (core MVP value): items from recipes are added only when missing from the inventory; the same ingredient from different recipes is merged (quantity summed, recipeIds joined); items with different units are never mixed.
@Injectable()
export class ShoppingService {
  constructor(
    private readonly inventory: InventoryService,
    private readonly prisma: PrismaService,
  ) {}

  async list(userId: string): Promise<ShoppingListItem[]> {
    const rows = await this.prisma.shoppingItem.findMany({
      where: { userId },
      orderBy: { name: 'asc' },
    });
    return rows.map(toDomain);
  }

  /** Manual addition */
  async add(
    userId: string,
    dto: AddShoppingItemDto,
  ): Promise<ShoppingListItem[]> {
    const name = normalizeIngredientName(dto.name);

    const existing = await this.prisma.shoppingItem.findFirst({
      where: { userId, name, unit: dto.unit },
    });
    if (existing) {
      await this.prisma.shoppingItem.update({
        where: { id: existing.id },
        data: {
          quantity: Math.round((existing.quantity + dto.quantity) * 100) / 100,
        },
      });
    } else {
      await this.prisma.shoppingItem.create({
        data: {
          id: randomUUID(),
          userId,
          name,
          quantity: dto.quantity,
          unit: dto.unit,
          recipeIds: '[]',
        },
      });
    }

    return this.list(userId);
  }

  /** Adds missing ingredients from a recipe; strings like "cheese (150 g)" / "cheese (missing 80 g)" are parsed here. */
  async addFromRecipe(
    userId: string,
    dto: AddFromRecipeDto,
  ): Promise<ShoppingListItem[]> {
    for (const raw of dto.missingIngredients) {
      const parsed = this.parseMissing(raw);
      if (!parsed) continue;

      // ===== SMART LIST CORE RULE =====
      // If the inventory already holds the needed quantity — skip.
      const hasEnough = await this.hasEnoughInInventory(
        userId,
        parsed.name,
        parsed.quantity,
        parsed.unit,
      );
      if (hasEnough) continue;

      const recipeId = dto.recipeId;
      const existing = await this.prisma.shoppingItem.findFirst({
        where: { userId, name: parsed.name, unit: parsed.unit },
      });

      if (existing) {
        const recipeIds = parseRecipeIds(existing.recipeIds);
        if (recipeId && recipeIds.includes(recipeId)) continue;

        await this.prisma.shoppingItem.update({
          where: { id: existing.id },
          data: {
            quantity:
              Math.round((existing.quantity + parsed.quantity) * 100) / 100,
            recipeIds: JSON.stringify(
              recipeId ? [...recipeIds, recipeId] : recipeIds,
            ),
          },
        });
      } else {
        await this.prisma.shoppingItem.create({
          data: {
            id: randomUUID(),
            userId,
            name: parsed.name,
            quantity: parsed.quantity,
            unit: parsed.unit,
            recipeIds: recipeId ? JSON.stringify([recipeId]) : '[]',
          },
        });
      }
    }

    return this.list(userId);
  }

  async toggle(
    userId: string,
    id: string,
    checked: boolean,
  ): Promise<ShoppingListItem> {
    const item = await this.prisma.shoppingItem.findFirst({
      where: { id, userId },
    });
    if (!item) throw new NotFoundException(`Shopping item ${id} not found`);

    const updated = await this.prisma.shoppingItem.update({
      where: { id },
      data: { checked },
    });
    return toDomain(updated);
  }

  async remove(userId: string, id: string): Promise<ShoppingListItem[]> {
    await this.prisma.shoppingItem.deleteMany({ where: { id, userId } });
    return this.list(userId);
  }

  /** Remove all checked items */
  async clearChecked(userId: string): Promise<ShoppingListItem[]> {
    await this.prisma.shoppingItem.deleteMany({
      where: { userId, checked: true },
    });
    return this.list(userId);
  }

  /** Remove all items from the shopping list */
  async clearAll(userId: string): Promise<void> {
    await this.prisma.shoppingItem.deleteMany({ where: { userId } });
  }

  /** Checks whether the inventory holds enough of the product; comparison in grams — "200 g" vs "1 шт" converts by average weight. */
  private async hasEnoughInInventory(
    userId: string,
    name: string,
    quantity: number,
    unit: Unit,
  ): Promise<boolean> {
    const pantry = await this.inventory.list(userId);
    const item = pantry.find((entry) => entry.name === name);
    if (!item) return false;

    const have = toGrams(item.name, item.quantity, item.unit);
    const need = toGrams(name, quantity, unit);
    return have >= need;
  }

  /** Parses strings like "cheese (missing 80 g)" or "cheese (150 g)". Accepts the legacy Russian "не хватает" prefix for compatibility. */
  private parseMissing(
    raw: string,
  ): { name: string; quantity: number; unit: 'g' | 'ml' } | null {
    const match = raw.match(
      /^(.+?)\s*\((?:(?:missing|не хватает)\s*)?([\d.,]+)\s*(g|ml)\)$/i,
    );
    if (match) {
      return {
        name: normalizeIngredientName(match[1]),
        quantity: parseFloat(match[2].replace(',', '.')),
        unit: match[3].toLowerCase() as 'g' | 'ml',
      };
    }
    // Unparseable — fall back to the name without quantity, 100 g default
    const nameOnly = raw.replace(/\s*\(.*\)\s*/, '').trim();
    if (!nameOnly) return null;
    return { name: normalizeIngredientName(nameOnly), quantity: 100, unit: 'g' };
  }
}

function parseRecipeIds(raw: string): string[] {
  try {
    const parsed = JSON.parse(raw);
    if (Array.isArray(parsed)) {
      return parsed.filter((value) => typeof value === 'string');
    }
  } catch {
    // corrupted record — treat as no recipes
  }
  return [];
}

function toDomain(row: ShoppingItemRow): ShoppingListItem {
  return {
    id: row.id,
    name: row.name,
    quantity: row.quantity,
    unit: row.unit as Exclude<Unit, 'pcs'>,
    recipeIds: parseRecipeIds(row.recipeIds),
    checked: row.checked,
  };
}
