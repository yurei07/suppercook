// AI layer: daily per-user generation quota backed by the AiUsage table.

import { HttpException, Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service';

/** Daily AI generation limit per user (freemium stub). */
const DEFAULT_DAILY_LIMIT = 20;

function todayUtc(): string {
  return new Date().toISOString().slice(0, 10);
}

/**
 * Tracks AI calls in the AiUsage table (userId + UTC day):
 * request count and total tokens (cost).
 * Exceeding the limit → 429. A race between two parallel requests may
 * overcount by ±1 — acceptable for an MVP.
 */
@Injectable()
export class QuotaService {
  private readonly limit = Number(
    process.env.AI_DAILY_LIMIT ?? DEFAULT_DAILY_LIMIT,
  );

  constructor(private readonly prisma: PrismaService) {}

  get dailyLimit(): number {
    return this.limit;
  }

  /** Throws 429 if the daily limit is exhausted. Consumes nothing. */
  async assertWithinLimit(userId: string): Promise<void> {
    if (!Number.isFinite(this.limit) || this.limit <= 0) {
      throw new HttpException('Daily AI limit reached', 429);
    }
    const row = await this.prisma.aiUsage.findUnique({
      where: { userId_day: { userId, day: todayUtc() } },
    });
    if (row && row.count >= this.limit) {
      throw new HttpException('Daily AI limit reached', 429);
    }
  }

  /** Records one generation and the accumulated tokens. */
  async recordUsage(userId: string, tokensUsed: number): Promise<void> {
    const day = todayUtc();
    const tokens = Number.isFinite(tokensUsed) ? Math.max(0, Math.round(tokensUsed)) : 0;

    await this.prisma.aiUsage.upsert({
      where: { userId_day: { userId, day } },
      update: { count: { increment: 1 }, tokens: { increment: tokens } },
      create: {
        id: randomUUID(),
        userId,
        day,
        count: 1,
        tokens,
      },
    });
  }

  /** Compatible with the old behavior: check the limit and consume one generation. */
  async consume(userId: string, tokensUsed = 0): Promise<void> {
    await this.assertWithinLimit(userId);
    await this.recordUsage(userId, tokensUsed);
  }
}
