// Auth service: registration, email verification, login, JWT issuing.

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
   * Registration: creates an inactive account and emails a 6-digit code.
   * A token is issued only after /auth/verify.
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
   * Email confirmation with the code from the letter.
   * On success → account active + JWT (already logged in).
   */
  async verify(email: string, code: string): Promise<AuthResponse> {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });
    if (!user) throw new NotFoundException('Verification not requested');

    if (user.emailVerified) {
      // Already verified: verify without a password must not issue a token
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

  /** Resend the code ("did not get the email" button). */
  async resend(email: string): Promise<{ sent: true }> {
    const user = await this.prisma.user.findUnique({
      where: { email: email.toLowerCase() },
    });
    if (user && !user.emailVerified) {
      await this.sendCode(user.id, user.email);
    }
  // The response is the same whether the address is registered or not — not revealed.
  return { sent: true };
  }

  async login(dto: LoginDto): Promise<AuthResponse> {
    const email = dto.email.toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });
    // Same error for unknown email and wrong password —
    // so registered addresses are not revealed.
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
    // Invalidate previous codes and send a new one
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
