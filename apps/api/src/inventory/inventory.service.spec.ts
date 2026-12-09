// Inventory service integration tests on a temporary SQLite database.

import { InventoryService } from './inventory.service';
import { PrismaService } from '../prisma/prisma.service';
import {
  createTestPrisma,
  deleteTestDatabase,
  pushTestSchema,
} from '../testing/test-db';

describe('InventoryService', () => {
  let prisma: PrismaService;
  let service: InventoryService;
  const userId = 'test-user';

  beforeAll(() => {
    pushTestSchema('test-inventory.db');
    prisma = createTestPrisma('test-inventory.db') as PrismaService;
    service = new InventoryService(prisma);
  });

  afterAll(async () => {
    await prisma.$disconnect();
    deleteTestDatabase('test-inventory.db');
  });

  beforeEach(async () => {
    await prisma.inventoryItem.deleteMany();
  });

  it('starts with an empty inventory', async () => {
    await expect(service.list(userId)).resolves.toEqual([]);
  });

  it('adds a product and returns it in the list', async () => {
    await service.add(userId, { name: 'яйцо', quantity: 6, unit: 'pcs' });
    const items = await service.list(userId);

    expect(items).toHaveLength(1);
    expect(items[0]).toMatchObject({ name: 'яйцо', quantity: 6, unit: 'pcs' });
  });

  it('sums quantity when the same product is added again', async () => {
    await service.add(userId, { name: 'Молоко', quantity: 500, unit: 'ml' });
    await service.add(userId, { name: 'молоко', quantity: 200, unit: 'ml' });

    const items = await service.list(userId);
    expect(items).toHaveLength(1);
    expect(items[0].quantity).toBe(700);
  });

  it('does not merge same name with different units', async () => {
    await service.add(userId, { name: 'сыр', quantity: 200, unit: 'g' });
    await service.add(userId, { name: 'сыр', quantity: 1, unit: 'pcs' });

    expect(await service.list(userId)).toHaveLength(2);
  });

  it('updates name and quantity', async () => {
    await service.add(userId, { name: 'лук', quantity: 2, unit: 'pcs' });
    const [item] = await service.list(userId);

    const updated = await service.update(userId, item.id, {
      name: 'лук репчатый',
      quantity: 3,
    });

    expect(updated).toMatchObject({ name: 'лук репчатый', quantity: 3 });
  });

  it('throws 404 when updating someone else\u2019s or a missing product', async () => {
    await service.add(userId, { name: 'морковь', quantity: 2, unit: 'pcs' });
    const [item] = await service.list(userId);

    await expect(
      service.update('other-user', item.id, { quantity: 5 }),
    ).rejects.toThrow('not found');
  });

  it('removes a product', async () => {
    await service.add(userId, { name: 'масло', quantity: 100, unit: 'g' });
    const [item] = await service.list(userId);

    const rest = await service.remove(userId, item.id);
    expect(rest).toHaveLength(0);
  });
});
