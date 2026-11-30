// Tests for ChatService against the mock AI provider.

import { MockAiProvider } from '../ai/mock.provider';
import { AiService } from '../ai/ai.service';
import { InventoryService } from '../inventory/inventory.service';
import { PrismaService } from '../prisma/prisma.service';
import {
  createTestPrisma,
  deleteTestDatabase,
  pushTestSchema,
} from '../testing/test-db';
import { ChatService } from './chat.service';

/**
 * Chat in mock mode (no OPENAI_API_KEY): the answer is built from the inventory.
 * We test the chat contract itself — the provider and fallback are covered
 * by AI unit tests.
 */
describe('ChatService (mock provider)', () => {
  let prisma: PrismaService;
  let service: ChatService;
  let inventory: InventoryService;
  const userId = 'chat-user';

  beforeAll(() => {
    pushTestSchema('test-chat.db');
    prisma = createTestPrisma('test-chat.db') as PrismaService;
    inventory = new InventoryService(prisma);
    const ai = new AiService(new MockAiProvider());
    service = new ChatService(ai, inventory);
  });

  afterAll(async () => {
    await prisma.$disconnect();
    deleteTestDatabase('test-chat.db');
  });

  beforeEach(async () => {
    await prisma.inventoryItem.deleteMany();
  });

  it('answers and suggests dishes when the inventory matches the database', async () => {
    await inventory.add(userId, { name: 'eggs', quantity: 4, unit: 'pcs' });

    const { data: reply } = await service.ask(userId, {
      message: 'What can I cook?',
      locale: 'en',
    });

    expect(reply.answer).toContain('Your pantry');
    expect(reply.answer).toContain('eggs');
    expect(reply.suggestions.length).toBeGreaterThan(0);
    expect(reply.suggestions[0].title.length).toBeGreaterThan(0);
  });

  it('with an empty inventory honestly says what to buy', async () => {
    const { data: reply } = await service.ask(userId, {
      message: 'What to cook?',
      locale: 'de',
    });

    expect(reply.answer).toContain('Vorrat');
  });
});
