// Param decorator exposing the authenticated user from the request.

import { createParamDecorator, ExecutionContext } from '@nestjs/common';

/**
 * Extracts the current user put into the request by the guard:
 * { userId } from the JWT or from the legacy x-user-id header.
 */
export const CurrentUser = createParamDecorator(
  (_data: unknown, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest();
    return request.user as { userId: string } | undefined;
  },
);
