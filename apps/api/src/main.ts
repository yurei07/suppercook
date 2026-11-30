// API bootstrap: body size limits, CORS, global validation pipe.

import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { json, urlencoded } from 'express';
import helmet from 'helmet';
import { AppModule } from './app.module';
import { isJwtSecretConfigured } from './auth/auth.constants';

async function bootstrap(): Promise<void> {
  // Photo recognition sends base64 images, so the default 100 KB JSON limit
  // is not enough.
  const app = await NestFactory.create(AppModule, { bodyParser: false });
  app.use(json({ limit: '20mb' }));
  app.use(urlencoded({ extended: true, limit: '20mb' }));

  app.use(helmet());

  if (!isJwtSecretConfigured()) {
    console.warn(
      '⚠️  JWT_SECRET is not set — using the dev secret. ' +
        'For production, copy apps/api/.env.example to .env and set your own.',
    );
  }

  // CORS: the mobile app calls the API from an emulator/device on another origin;
  // CORS_ORIGINS="https://app.example.com,https://web.example.com" is a whitelist;
  // unset reflects any origin (dev mode).
  const origins = process.env.CORS_ORIGINS?.split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  app.enableCors({ origin: origins && origins.length ? origins : true });

  // DTO validation: whitelist + transformation into typed values
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
    }),
  );

  const port = Number(process.env.PORT ?? 3000);
  await app.listen(port);
  console.log(`🍲 Suppercook API ready → http://localhost:${port}`);
}

void bootstrap();
