// Tests for the daily AI generation quota (protection against token cost overrun).

import { HttpException } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service';
import {
  createTestPrisma,
  deleteTestDatabase,
  pushTestSchema,
} from '../testing/test-db';
import { QuotaService } from './quota.service';

describe('QuotaService', () => {
  let prisma: PrismaService;
  let service: QuotaService;

  beforeAll(() => {
    pushTestSchema('test-quota.db');
    prisma = createTestPrisma('test-quota.db') as PrismaService;
    service = new QuotaService(prisma);
  });

  afterAll(async () => {
    await prisma.$disconnect();
    deleteTestDatabase('test-quota.db');
  });

  beforeEach(async () => {
    await prisma.aiUsage.deleteMany();
  });

  it('allows requests within the daily limit', async () => {
    const userId = randomUUID();
    const limit = service.dailyLimit;
    expect(limit).toBeGreaterThan(0);

    for (let i = 0; i < limit; i++) {
      await expect(service.consume(userId)).resolves.toBeUndefined();
    }
    const row = await prisma.aiUsage.findFirst({ where: { userId } });
    expect(row!.count).toBe(limit);
  });

  it('recordUsage accumulates tokens on top of the generation counter', async () => {
    const userId = randomUUID();
    await service.recordUsage(userId, 1200);
    await service.recordUsage(userId, 800);

    const row = await prisma.aiUsage.findFirst({ where: { userId } });
    expect(row!.count).toBe(2);
    expect(row!.tokens).toBe(2000);
  });

  it('assertWithinLimit does not consume a generation by itself', async () => {
    const userId = randomUUID();
    for (let i = 0; i < service.dailyLimit; i++) await service.consume(userId);

    // Limit exhausted — checking is allowed, consuming is not
    await expect(service.assertWithinLimit(userId)).rejects.toThrow('limit');
    const row = await prisma.aiUsage.findFirst({ where: { userId } });
    expect(row!.count).toBe(service.dailyLimit);
  });

  it('throws 429 after the daily limit is exhausted', async () => {
    const userId = randomUUID();
    const limit = service.dailyLimit;
    for (let i = 0; i < limit; i++) await service.consume(userId);

    const err = await service.consume(userId).catch((e) => e);
    expect(err).toBeInstanceOf(HttpException);
    expect(err.getStatus()).toBe(429);
  });

  it('counts the limit separately per user', async () => {
    const exhausted = randomUUID();
    const fresh = randomUUID();
    for (let i = 0; i < service.dailyLimit; i++) await service.consume(exhausted);

    await expect(service.consume(exhausted)).rejects.toThrow('limit');
    await expect(service.consume(fresh)).resolves.toBeUndefined();
  });

  it('keeps a separate counter for each UTC day', async () => {
    const userId = randomUUID();
    const day = new Date().toISOString().slice(0, 10);
    for (let i = 0; i < service.dailyLimit; i++) await service.consume(userId);

    await expect(service.consume(userId)).rejects.toThrow();

    // Simulate "tomorrow": shift the day in the record
    await prisma.aiUsage.updateMany({
      where: { userId },
      data: { day: '2000-01-01' },
    });
    // Today's record is gone — the quota is available again
    await expect(service.consume(userId)).resolves.toBeUndefined();

    const rows = await prisma.aiUsage.findMany({ where: { userId } });
    expect(rows).toHaveLength(2);
    expect(rows.find((r) => r.day === '2000-01-01')!.count).toBe(day ? service.dailyLimit : 0);
  });
});
