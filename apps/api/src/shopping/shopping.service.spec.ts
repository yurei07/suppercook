// Smart shopping list tests — core MVP value: inventory diff, deduplication, string parsing.

import { InventoryService } from '../inventory/inventory.service';
import { PrismaService } from '../prisma/prisma.service';
import {
  createTestPrisma,
  deleteTestDatabase,
  pushTestSchema,
} from '../testing/test-db';
import { ShoppingService } from './shopping.service';

describe('ShoppingService', () => {
  let prisma: PrismaService;
  let service: ShoppingService;
  let inventory: InventoryService;
  const userId = 'test-user';

  beforeAll(() => {
    pushTestSchema('test-shopping.db');
    prisma = createTestPrisma('test-shopping.db') as PrismaService;
    inventory = new InventoryService(prisma);
    service = new ShoppingService(inventory, prisma);
  });

  afterAll(async () => {
    await prisma.$disconnect();
    deleteTestDatabase('test-shopping.db');
  });

  beforeEach(async () => {
    await prisma.shoppingItem.deleteMany();
    await prisma.inventoryItem.deleteMany();
  });

  describe('addFromRecipe — smart diff', () => {
    it('does NOT add a product that is sufficiently stocked in the inventory', async () => {
      // The user has 500 g of flour, the recipe needs 300 g
      await inventory.add(userId, { name: 'мука', quantity: 500, unit: 'g' });

      await service.addFromRecipe(userId, {
        missingIngredients: ['мука (300 g)'],
        recipeId: 'r1',
      });

      expect(await service.list(userId)).toHaveLength(0);
    });

    it('adds a product missing from the inventory', async () => {
      await service.addFromRecipe(userId, {
        missingIngredients: ['сметана (200 g)'],
        recipeId: 'r1',
      });

      const items = await service.list(userId);
      expect(items).toHaveLength(1);
      expect(items[0]).toMatchObject({
        name: 'сметана',
        quantity: 200,
        unit: 'g',
      });
    });

    it('adds a product when the stocked quantity is not enough', async () => {
      await inventory.add(userId, { name: 'сыр', quantity: 50, unit: 'g' });

      await service.addFromRecipe(userId, {
        missingIngredients: ['сыр (missing 150 g)'],
        recipeId: 'r1',
      });

      const items = await service.list(userId);
      expect(items).toHaveLength(1);
      expect(items[0].quantity).toBe(150);
    });

    it('parses the format "cheese (missing 80 g)"', async () => {
      await service.addFromRecipe(userId, {
        missingIngredients: ['сыр (missing 80 g)'],
      });

      expect((await service.list(userId))[0]).toMatchObject({
        name: 'сыр',
        quantity: 80,
        unit: 'g',
      });
    });
  });

  describe('deduplication', () => {
    it('merges the same ingredient from two recipes', async () => {
      await service.addFromRecipe(userId, {
        missingIngredients: ['лук (100 g)'],
        recipeId: 'r1',
      });
      await service.addFromRecipe(userId, {
        missingIngredients: ['лук (50 g)'],
        recipeId: 'r2',
      });

      const items = await service.list(userId);
      expect(items).toHaveLength(1);
      expect(items[0].quantity).toBe(150);
      expect(items[0].recipeIds).toEqual(['r1', 'r2']);
    });

    it('does not double the quantity when the same recipe is added twice', async () => {
      await service.addFromRecipe(userId, {
        missingIngredients: ['лук (100 g)'],
        recipeId: 'r1',
      });
      await service.addFromRecipe(userId, {
        missingIngredients: ['лук (100 g)'],
        recipeId: 'r1',
      });

      expect((await service.list(userId))[0].quantity).toBe(100);
    });
  });

  describe('list operations', () => {
    it('adds a manual addition to an existing item', async () => {
      await service.add(userId, { name: 'Хлеб', quantity: 1, unit: 'g' });
      await service.add(userId, { name: 'хлеб', quantity: 2, unit: 'g' });

      const items = await service.list(userId);
      expect(items).toHaveLength(1);
      expect(items[0].quantity).toBe(3);
    });

    it('marks an item as bought', async () => {
      await service.add(userId, { name: 'масло', quantity: 100, unit: 'g' });
      const [item] = await service.list(userId);

      const updated = await service.toggle(userId, item.id, true);
      expect(updated.checked).toBe(true);
    });

    it('removes only checked items via clearChecked', async () => {
      await service.add(userId, { name: 'масло', quantity: 100, unit: 'g' });
      await service.add(userId, { name: 'сахар', quantity: 200, unit: 'g' });
      const [first, second] = await service.list(userId);

      await service.toggle(userId, first.id, true);
      const rest = await service.clearChecked(userId);

      expect(rest).toHaveLength(1);
      expect(rest[0].id).toBe(second.id);
    });

    it('clears the whole shopping list', async () => {
      await service.add(userId, { name: 'масло', quantity: 100, unit: 'g' });
      await service.add(userId, { name: 'сахар', quantity: 200, unit: 'g' });

      await service.clearAll(userId);

      expect(await service.list(userId)).toHaveLength(0);
    });
  });
});
