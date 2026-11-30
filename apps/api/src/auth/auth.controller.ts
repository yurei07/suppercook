// Auth endpoints: register, verify, login, resend with strict throttling.

import { Controller, Get, HttpCode, Post, Body } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service';
import { CurrentUser } from './current-user.decorator';
import { Public } from './public.decorator';
import { LoginDto, RegisterDto, ResendDto, VerifyDto } from './auth.dto';

// Login/register are brute-force targets; the limit is stricter than the global one.
const AUTH_THROTTLE = { default: { limit: 10, ttl: 60_000 } };

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  /** Registration: a code is emailed, the account is activated via verify. */
  @Public()
  @Throttle(AUTH_THROTTLE)
  @Post('register')
  register(@Body() dto: RegisterDto) {
    return this.auth.register(dto);
  }

  @Public()
  @Throttle(AUTH_THROTTLE)
  @HttpCode(200)
  @Post('login')
  login(@Body() dto: LoginDto) {
    return this.auth.login(dto);
  }

  /** Email confirmation with the code from the letter → JWT. */
  @Public()
  @Throttle(AUTH_THROTTLE)
  @HttpCode(200)
  @Post('verify')
  verify(@Body() dto: VerifyDto) {
    return this.auth.verify(dto.email, dto.code);
  }

  @Public()
  @Throttle(AUTH_THROTTLE)
  @HttpCode(200)
  @Post('resend')
  resend(@Body() dto: ResendDto) {
    return this.auth.resend(dto.email);
  }

  @Get('me')
  me(@CurrentUser() user: { userId: string }) {
    return this.auth.me(user.userId);
  }
}
