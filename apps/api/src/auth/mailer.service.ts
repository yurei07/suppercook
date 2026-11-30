// Email sending with a dev fallback that logs the code instead.

import { Injectable, Logger } from '@nestjs/common';
import * as nodemailer from 'nodemailer';

/**
 * Email sending. If SMTP_HOST is not set, runs in dev mode:
 * no email is sent, the code is printed to the API log (read it to confirm
 * the email in development).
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
      this.log.log(`SMTP configured: ${host}`);
    } else {
      this.transporter = null;
      this.log.warn(
        'SMTP_HOST not set — emails are not sent, the verification code is written to the log (dev mode)',
      );
    }
  }

  get isConfigured(): boolean {
    return this.transporter !== null;
  }

  async sendVerificationCode(to: string, code: string): Promise<void> {
    if (!this.transporter) {
      this.log.log(`📬 Verification code for ${to}: ${code}`);
      return;
    }
    await this.transporter.sendMail({
      from: this.from,
      to,
      subject: 'Suppercook — verification code',
      text: `Your verification code: ${code}\n\nValid for 24 hours.`,
      html: `<p>Your verification code:</p><p style="font-size:28px;font-weight:bold;letter-spacing:6px">${code}</p><p>Valid for 24 hours.</p>`,
    });
  }
}
