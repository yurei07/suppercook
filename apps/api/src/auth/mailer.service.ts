import { Injectable, Logger } from '@nestjs/common';
import * as nodemailer from 'nodemailer';

/**
 * Отправка писем. Если SMTP_HOST не задан — работает в dev-режиме:
 * письмо не уходит, код выводится в лог API (читай его, чтобы подтвердить
 * почту в девелопменте).
 */
@Injectable()
export class MailerService {
  private readonly log = new Logger(MailerService.name);
  private readonly transporter: nodemailer.Transporter | null;
  private readonly from: string | undefined;

  constructor() {
    const host = process.env.SMTP_HOST;
    if (host) {
      this.transporter = nodemailer.createTransport({
        host,
        port: Number(process.env.SMTP_PORT ?? 587),
        secure: process.env.SMTP_SECURE === 'true',
        auth: process.env.SMTP_USER
          ? {
              user: process.env.SMTP_USER,
              pass: process.env.SMTP_PASSWORD,
            }
          : undefined,
      });
      this.from = process.env.SMTP_FROM ?? 'Suppercook <no-reply@suppercook.app>';
      this.log.log(`SMTP настроен: ${host}`);
    } else {
      this.transporter = null;
      this.log.warn(
        'SMTP_HOST не задан — письма не отправляются, код подтверждения пишется в лог (dev-режим)',
      );
    }
  }

  get isConfigured(): boolean {
    return this.transporter !== null;
  }

  async sendVerificationCode(to: string, code: string): Promise<void> {
    if (!this.transporter) {
      this.log.log(`📬 Код подтверждения для ${to}: ${code}`);
      return;
    }
    await this.transporter.sendMail({
      from: this.from,
      to,
      subject: 'Suppercook — код подтверждения',
      text: `Ваш код подтверждения: ${code}\n\nДействителен 24 часа.`,
      html: `<p>Ваш код подтверждения:</p><p style="font-size:28px;font-weight:bold;letter-spacing:6px">${code}</p><p>Действителен 24 часа.</p>`,
    });
  }
}
