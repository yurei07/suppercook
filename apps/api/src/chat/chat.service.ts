// Chat service: combines inventory context with the AI layer.

import { Injectable } from '@nestjs/common';
import { AiService } from '../ai/ai.service';
import { ChatOutput } from '../ai/schemas';
import { InventoryService } from '../inventory/inventory.service';
import { ChatDto } from './chat.dto';

/** Chat: the user's question + the current inventory as context. */
@Injectable()
export class ChatService {
  constructor(
    private readonly ai: AiService,
    private readonly inventory: InventoryService,
  ) {}

  /** Returns the answer and tokens spent (for the quota). */
  async ask(
    userId: string,
    dto: ChatDto,
  ): Promise<{ data: ChatOutput; tokensUsed: number }> {
    const inventory = await this.inventory.list(userId);
    const { data, tokensUsed } = await this.ai.chat({
      message: dto.message,
      inventory: inventory.map((item) => ({
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
      })),
      context: {
        locale: dto.locale ?? 'en',
        allergens: dto.allergens ?? [],
      },
    });
    return { data, tokensUsed };
  }
}
