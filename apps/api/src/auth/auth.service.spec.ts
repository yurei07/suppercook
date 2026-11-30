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

/** Пойманный Mailer: письмо не отправляем, но код знаем. */
class CapturingMailer {
  sent: Array<{ to: string; code: string }> = [];

  async sendVerificationCode(to: string, code: string): Promise<void> {
    this.sent.push({ to, code });
  }
}

/** Тесты аутентификации: регистрация → подтверждение → логин. */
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
    it('создаёт неподтверждённый аккаунт и шлёт 6-значный код', async () => {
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
      // В базе лежит хэш кода, не сам код
      const stored = await prisma.verificationCode.findFirst();
      expect(stored!.codeHash).toBe(
        createHash('sha256').update(lastCode()).digest('hex'),
      );
    });

    it('отклоняет повторную регистрацию того же email (409)', async () => {
      await service.register({ email: 'dup@test.io', password: 'password-1' });
      await expect(
        service.register({ email: 'dup@test.io', password: 'password-2' }),
      ).rejects.toThrow(ConflictException);
    });
  });

  describe('verify', () => {
    it('верным кодом активирует аккаунт и выдаёт JWT', async () => {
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

    it('неверным кодом — 401, аккаунт не активен', async () => {
      await service.register({ email: 'badcode@test.io', password: 'password-1' });
      await expect(
        service.verify('badcode@test.io', '000000'),
      ).rejects.toThrow(UnauthorizedException);
      const dbUser = await prisma.user.findUnique({
        where: { email: 'badcode@test.io' },
      });
      expect(dbUser!.emailVerified).toBe(false);
    });

    it('повторно использованный код не работает', async () => {
      await service.register({ email: 'once@test.io', password: 'password-1' });
      const code = lastCode();
      await service.verify('once@test.io', code);
      // Второй verify уже не выдаёт токен (аккаунт подтверждён — нужен login)
      await expect(service.verify('once@test.io', code)).rejects.toThrow(
        BadRequestException,
      );
    });

    it('коды старше 24 часов не принимаются', async () => {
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
    it('присылает новый код, старый перестаёт действовать', async () => {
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

    it('не раскрывает, зарегистрирован ли адрес', async () => {
      await expect(service.resend('ghost@test.io')).resolves.toEqual({ sent: true });
      expect(mailer.sent).toHaveLength(0);
    });
  });

  describe('login', () => {
    it('не пускает неподтверждённый аккаунт (403)', async () => {
      await service.register({ email: 'unverified@test.io', password: 'password-1' });
      const err = await service
        .login({ email: 'unverified@test.io', password: 'password-1' })
        .catch((e) => e);
      expect(err).toBeInstanceOf(ForbiddenException);
      expect(err.message).toBe('EMAIL_NOT_VERIFIED');
    });

    it('пускает с верным паролем после подтверждения', async () => {
      await service.register({ email: 'login@test.io', password: 'password-1' });
      await service.verify('login@test.io', lastCode());
      const res = await service.login({
        email: 'login@test.io',
        password: 'password-1',
      });
      const payload = jwt.verify(res.token) as { sub: string };
      expect(payload.sub).toBe(res.user.id);
    });

    it('отклоняет неверный пароль (401)', async () => {
      await service.register({ email: 'wrongpw@test.io', password: 'password-1' });
      await service.verify('wrongpw@test.io', lastCode());
      await expect(
        service.login({ email: 'wrongpw@test.io', password: 'wrong-password' }),
      ).rejects.toThrow(UnauthorizedException);
    });
  });

  describe('me', () => {
    it('возвращает профиль с флагом подтверждения', async () => {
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
