// App root module: feature modules, global config, throttling and auth guards.

import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { ConfigModule } from '@nestjs/config';
import { AiModule } from './ai/ai.module';
import { AuthModule } from './auth/auth.module';
import { ChatModule } from './chat/chat.module';
import { JwtAuthGuard } from './auth/jwt-auth.guard';
import { HealthModule } from './health/health.module';
import { InventoryModule } from './inventory/inventory.module';
import { PlannerModule } from './planner/planner.module';
import { PrismaModule } from './prisma/prisma.module';
import { RecipesModule } from './recipes/recipes.module';
import { ShoppingModule } from './shopping/shopping.module';
import { RootController } from './root.controller';

// Global request limits: protection against brute force and AI abuse.
const GLOBAL_THROTTLE = { ttl: 60_000, limit: 120 };

@Module({
  imports: [
    // isGlobal: process.env is available everywhere without re-import
    ConfigModule.forRoot({ isGlobal: true }),
    ThrottlerModule.forRoot([{ ttl: GLOBAL_THROTTLE.ttl, limit: GLOBAL_THROTTLE.limit }]),
    PrismaModule,
    AuthModule,
    ChatModule,
    HealthModule,
    InventoryModule,
    PlannerModule,
    RecipesModule,
    ShoppingModule,
    AiModule,
  ],
  controllers: [RootController],
  providers: [
    // Order matters: rate limit first, then auth
    { provide: APP_GUARD, useClass: ThrottlerGuard },
    { provide: APP_GUARD, useClass: JwtAuthGuard },
  ],
})
export class AppModule {}
