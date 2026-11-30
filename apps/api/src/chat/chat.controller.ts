// Chat endpoint with per-user AI quota accounting.

import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { QuotaService } from '../ai/quota.service';
import { CurrentUser } from '../auth/current-user.decorator';
import { ChatDto } from './chat.dto';
import { ChatService } from './chat.service';

// Chat is an AI call; the limit is stricter than the global one.
const CHAT_THROTTLE = { default: { limit: 20, ttl: 60_000 } };

@Controller('chat')
export class ChatController {
  constructor(
    private readonly chatService: ChatService,
    private readonly quota: QuotaService,
  ) {}

  @Post()
  @HttpCode(200)
  @Throttle(CHAT_THROTTLE)
  async ask(
    @Body() dto: ChatDto,
    @CurrentUser() user: { userId: string },
  ) {
    await this.quota.assertWithinLimit(user.userId);
    const { data, tokensUsed } = await this.chatService.ask(user.userId, dto);
    await this.quota.recordUsage(user.userId, tokensUsed);
    return data;
  }
}
