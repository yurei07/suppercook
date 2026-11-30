// Decorator marking routes as publicly accessible.

import { SetMetadata } from '@nestjs/common';

/** Marks a route public — JwtAuthGuard lets it through. */
export const IS_PUBLIC_KEY = 'isPublic';
export const Public = () => SetMetadata(IS_PUBLIC_KEY, true);
