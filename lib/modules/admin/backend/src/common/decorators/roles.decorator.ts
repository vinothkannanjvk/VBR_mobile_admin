import { SetMetadata } from '@nestjs/common';
import { UserRole } from '@prisma/client';

export const ROLES_KEY = 'roles';
export const Roles = (...roles: UserRole[]) => SetMetadata(ROLES_KEY, roles);

export const ADMIN_ROLES: UserRole[] = [
  UserRole.SUPER_ADMIN,
  UserRole.CONTENT_ADMIN,
  UserRole.NOTIFICATION_ADMIN,
  UserRole.VIEWER,
];

export const CONTENT_EDITOR_ROLES: UserRole[] = [
  UserRole.SUPER_ADMIN,
  UserRole.CONTENT_ADMIN,
];

export const NOTIFICATION_EDITOR_ROLES: UserRole[] = [
  UserRole.SUPER_ADMIN,
  UserRole.NOTIFICATION_ADMIN,
];
