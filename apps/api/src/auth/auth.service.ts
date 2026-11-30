import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { randomUUID } from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service';
import { MailerService } from './mailer.service';
import { LoginDto, RegisterDto } from './auth.dto';
import { codeExpiry, generateCode, hashCode } from './verification.util';

const BCRYPT_ROUNDS = 10;

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly mailer: MailerService,
  ) {}

  /**
   * Регистрация: создаёт аккаунт неактивированным и шлёт 6-значный код
   * на почту. Токен выдаётся только после /auth/verify.
   */
  async register(dto: RegisterDto): Promise<{ needsVerification: true }> {
    const email = dto.email.toLowerCase();
    const existing = await this.prisma.user.findUnique({ where: { email } });
    if (existing) throw new ConflictException('Email already registered');

    const passwordHash = await bcrypt.hash(dto.password, BCRYPT_ROUNDS);
    const user = await this.prisma.user.create({
      data: { id: randomUUID(), email, passwordHash },
    });
    await this.sendCode(user.id, email);
    return { needsVerification: true };
  }

  /**
   * Подтверждение почты кодом из письма.
   * Успех → аккаунт активен + JWT (сразу залогинены).
   */
  async verify(email: string, code: string): Promise<AuthResponse> {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });
    if (!user) throw new NotFoundException('Verification not requested');

    if (user.emailVerified) {
      // Уже подтверждён: verify без пароля не должен выдавать токен
      throw new BadRequestException('Email already verified — sign in instead');
    }

    const record = await this.prisma.verificationCode.findFirst({
      where: { userId: user.id, usedAt: null, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
    });
    if (!record || record.codeHash !== hashCode(code)) {
      throw new UnauthorizedException('Invalid or expired code');
    }

    await this.prisma.$transaction([
      this.prisma.verificationCode.update({
        where: { id: record.id },
        data: { usedAt: new Date() },
      }),
      this.prisma.user.update({
        where: { id: user.id },
        data: { emailVerified: true },
      }),
    ]);
    return this.issueToken(user.id, user.email);
  }

  /** Повторная отправка кода (кнопка «не пришло письмо»). */
  async resend(email: string): Promise<{ sent: true }> {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });
    if (user && !user.emailVerified) {
      await this.sendCode(user.id, user.email);
    }
    // Ответ одинаковый, зарегистрирован адрес или нет — не раскрываем.
    return { sent: true };
  }

  async login(dto: LoginDto): Promise<AuthResponse> {
    const email = dto.email.toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });
    // Одинаковая ошибка для неизвестного email и неверного пароля —
    // чтобы не раскрывать, какие адреса зарегистрированы.
    if (!user) throw new UnauthorizedException('Invalid email or password');

    const passwordOk = await bcrypt.compare(dto.password, user.passwordHash);
    if (!passwordOk) throw new UnauthorizedException('Invalid email or password');

    if (!user.emailVerified) {
      throw new ForbiddenException('EMAIL_NOT_VERIFIED');
    }
    return this.issueToken(user.id, user.email);
  }

  async me(userId: string): Promise<{ id: string; email: string; emailVerified: boolean }> {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) throw new NotFoundException('User not found');
    return {
      id: user.id,
      email: user.email,
      emailVerified: user.emailVerified,
    };
  }

  private async sendCode(userId: string, email: string): Promise<void> {
    // Аннулируем прежние коды и присылаем новый
    await this.prisma.verificationCode.updateMany({
      where: { userId, usedAt: null },
      data: { usedAt: new Date() },
    });
    const code = generateCode();
    await this.prisma.verificationCode.create({
      data: {
        id: randomUUID(),
        userId,
        codeHash: hashCode(code),
        expiresAt: codeExpiry(),
      },
    });
    await this.mailer.sendVerificationCode(email, code);
  }

  private async issueToken(userId: string, email: string): Promise<AuthResponse> {
    const token = await this.jwt.signAsync({ sub: userId, email });
    return { token, user: { id: userId, email } };
  }
}

export type AuthResponse = {
  token: string;
  user: { id: string; email: string };
};
