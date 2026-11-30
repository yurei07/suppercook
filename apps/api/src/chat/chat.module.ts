import { Module } from '@nestjs/common';
import { AiModule } from '../ai/ai.module';
import { InventoryModule } from '../inventory/inventory.module';
import { ChatController } from './chat.controller';
import { ChatService } from './chat.service';

@Module({
  imports: [AiModule, InventoryModule],
  controllers: [ChatController],
  providers: [ChatService],
})
export class ChatModule {}
