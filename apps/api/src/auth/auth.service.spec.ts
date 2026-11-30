// Tests for AuthService: register → verify → login flows.

import { JwtService } from '@nestjs/jwt';
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  UnauthorizedException,
} from '@nestjs/common';
import * as bcrypt from 'bcryptjs';
import { createHash } from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service';
import {
  createTestPrisma,
  deleteTestDatabase,
  pushTestSchema,
} from '../testing/test-db';
import { AuthService } from './auth.service';
import { MailerService } from './mailer.service';

/** Capturing mailer: no email is sent, but the code is known. */
class CapturingMailer {
  sent: Array<{ to: string; code: string }> = [];

  async sendVerificationCode(to: string, code: string): Promise<void> {
    this.sent.push({ to, code });
  }
}

/** Auth tests: register → verify → login. */
describe('AuthService', () => {
  let prisma: PrismaService;
  let service: AuthService;
  let jwt: JwtService;
  let mailer: CapturingMailer;

  const lastCode = () => {
    const sent = mailer.sent[mailer.sent.length - 1];
    expect(sent).toBeDefined();
    return sent!.code;
  };

  beforeAll(() => {
    pushTestSchema('test-auth.db');
    prisma = createTestPrisma('test-auth.db') as PrismaService;
    jwt = new JwtService({ secret: 'test-secret' });
    mailer = new CapturingMailer();
    service = new AuthService(
      prisma,
      jwt,
      mailer as unknown as MailerService,
    );
  });

  afterAll(async () => {
    await prisma.$disconnect();
    deleteTestDatabase('test-auth.db');
  });

  beforeEach(async () => {
    await prisma.verificationCode.deleteMany();
    await prisma.aiUsage.deleteMany();
    await prisma.user.deleteMany();
    mailer.sent = [];
  });

  describe('register', () => {
    it('creates an unverified account and sends a 6-digit code', async () => {
      const res = await service.register({
        email: 'Cook@Example.com',
        password: 'super-secret-1',
      });

      expect(res).toEqual({ needsVerification: true });

      const dbUser = await prisma.user.findUnique({
        where: { email: 'cook@example.com' },
      });
      expect(dbUser).not.toBeNull();
      expect(dbUser!.emailVerified).toBe(false);
      expect(dbUser!.passwordHash).not.toBe('super-secret-1');
      expect(await bcrypt.compare('super-secret-1', dbUser!.passwordHash)).toBe(true);

      expect(mailer.sent).toHaveLength(1);
      expect(mailer.sent[0].to).toBe('cook@example.com');
      expect(lastCode()).toMatch(/^\d{6}$/);
      // The code hash is stored in the DB, not the code itself
      const stored = await prisma.verificationCode.findFirst();
      expect(stored!.codeHash).toBe(
        createHash('sha256').update(lastCode()).digest('hex'),
      );
    });

    it('rejects duplicate registration of the same email (409)', async () => {
      await service.register({ email: 'dup@test.io', password: 'password-1' });
      await expect(
        service.register({ email: 'dup@test.io', password: 'password-2' }),
      ).rejects.toThrow(ConflictException);
    });
  });

  describe('verify', () => {
    it('activates the account with a correct code and issues a JWT', async () => {
      await service.register({ email: 'verify@test.io', password: 'password-1' });
      const code = lastCode();

      const res = await service.verify('verify@test.io', code);
      const payload = jwt.verify(res.token) as { sub: string };
      expect(payload.sub).toBe(res.user.id);

      const dbUser = await prisma.user.findUnique({
        where: { email: 'verify@test.io' },
      });
      expect(dbUser!.emailVerified).toBe(true);
    });

    it('wrong code → 401, account stays inactive', async () => {
      await service.register({ email: 'badcode@test.io', password: 'password-1' });
      await expect(
        service.verify('badcode@test.io', '000000'),
      ).rejects.toThrow(UnauthorizedException);
      const dbUser = await prisma.user.findUnique({
        where: { email: 'badcode@test.io' },
      });
      expect(dbUser!.emailVerified).toBe(false);
    });

    it('a reused code no longer works', async () => {
      await service.register({ email: 'once@test.io', password: 'password-1' });
      const code = lastCode();
      await service.verify('once@test.io', code);
      // The second verify no longer issues a token (account verified — login required)
      await expect(service.verify('once@test.io', code)).rejects.toThrow(
        BadRequestException,
      );
    });

    it('codes older than 24 hours are rejected', async () => {
      await service.register({ email: 'expired@test.io', password: 'password-1' });
      await prisma.verificationCode.updateMany({
        data: { expiresAt: new Date(Date.now() - 1000) },
      });
      await expect(
        service.verify('expired@test.io', lastCode()),
      ).rejects.toThrow(UnauthorizedException);
    });
  });

  describe('resend', () => {
    it('sends a new code and invalidates the old one', async () => {
      await service.register({ email: 'resend@test.io', password: 'password-1' });
      const firstCode = lastCode();

      await service.resend('resend@test.io');
      const secondCode = lastCode();
      expect(secondCode).not.toBe(firstCode);

      await expect(service.verify('resend@test.io', firstCode)).rejects.toThrow(
        UnauthorizedException,
      );
      await expect(service.verify('resend@test.io', secondCode)).resolves.toBeDefined();
    });

    it('does not reveal whether the address is registered', async () => {
      await expect(service.resend('ghost@test.io')).resolves.toEqual({ sent: true });
      expect(mailer.sent).toHaveLength(0);
    });
  });

  describe('login', () => {
    it('blocks unverified accounts (403)', async () => {
      await service.register({ email: 'unverified@test.io', password: 'password-1' });
      const err = await service
        .login({ email: 'unverified@test.io', password: 'password-1' })
        .catch((e) => e);
      expect(err).toBeInstanceOf(ForbiddenException);
      expect(err.message).toBe('EMAIL_NOT_VERIFIED');
    });

    it('allows login with a correct password after verification', async () => {
      await service.register({ email: 'login@test.io', password: 'password-1' });
      await service.verify('login@test.io', lastCode());
      const res = await service.login({
        email: 'login@test.io',
        password: 'password-1',
      });
      const payload = jwt.verify(res.token) as { sub: string };
      expect(payload.sub).toBe(res.user.id);
    });

    it('rejects a wrong password (401)', async () => {
      await service.register({ email: 'wrongpw@test.io', password: 'password-1' });
      await service.verify('wrongpw@test.io', lastCode());
      await expect(
        service.login({ email: 'wrongpw@test.io', password: 'wrong-password' }),
      ).rejects.toThrow(UnauthorizedException);
    });
  });

  describe('me', () => {
    it('returns the profile with the verification flag', async () => {
      await service.register({ email: 'me@test.io', password: 'password-1' });
      const res = await service.verify('me@test.io', lastCode());
      await expect(service.me(res.user.id)).resolves.toEqual({
        id: res.user.id,
        email: 'me@test.io',
        emailVerified: true,
      });
    });
  });
});
