import { ForbiddenException, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { UserRole } from '@prisma/client';
import * as argon2 from 'argon2';
import { AuthService } from './auth.service';

describe('AuthService', () => {
  let service: AuthService;
  let prisma: {
    user: {
      findFirst: jest.Mock;
      findUnique: jest.Mock;
      findUniqueOrThrow: jest.Mock;
      count: jest.Mock;
      create: jest.Mock;
      update: jest.Mock;
    };
    userLoginLog: { create: jest.Mock };
    refreshToken: {
      create: jest.Mock;
      findMany: jest.Mock;
      update: jest.Mock;
      updateMany: jest.Mock;
    };
    adminRoleConfig: { findUnique: jest.Mock };
    $transaction: jest.Mock;
  };

  beforeEach(() => {
    prisma = {
      user: {
        findFirst: jest.fn(),
        findUnique: jest.fn(),
        findUniqueOrThrow: jest.fn(),
        count: jest.fn(),
        create: jest.fn(),
        update: jest.fn(),
      },
      userLoginLog: { create: jest.fn() },
      refreshToken: {
        create: jest.fn(),
        findMany: jest.fn(),
        update: jest.fn(),
        updateMany: jest.fn(),
      },
      adminRoleConfig: { findUnique: jest.fn() },
      $transaction: jest.fn().mockResolvedValue([]),
    };

    const jwtService = new JwtService({});
    const configService = new ConfigService({
      JWT_ACCESS_SECRET: 'test-access-secret-32-chars-minimum',
      JWT_ACCESS_EXPIRES_IN: '15m',
      JWT_REFRESH_SECRET: 'test-refresh-secret-32-chars-minimum',
      JWT_REFRESH_EXPIRES_IN: '7d',
    });

    service = new AuthService(prisma as never, jwtService, configService);
  });

  it('registers a new mobile user and issues tokens', async () => {
    prisma.user.findFirst.mockResolvedValue(null);
    prisma.user.count.mockResolvedValue(5);
    prisma.user.create.mockImplementation(async ({ data }) => ({
      id: 'usr-1',
      ...data,
      selectedCountry: null,
      selectedSegment: null,
      notificationsEnabled: true,
      language: 'English',
      lastLoginAt: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    }));
    prisma.refreshToken.create.mockResolvedValue({ id: 'rt-1' });

    const res = await service.register({
      fullName: 'Test User',
      email: 'test@vbranalyst.com',
      phone: '+60 12-345 6789',
      password: 'password123',
      agreeToTerms: true,
    });

    expect(res.user.email).toBe('test@vbranalyst.com');
    expect(res.user.displayId).toBe('USR-1106');
    expect(res.accessToken).toBeDefined();
    expect(res.refreshToken).toBeDefined();
  });

  it('logs in mobile user with valid password and records login log', async () => {
    const hash = await argon2.hash('password123');
    const mockUser = {
      id: 'usr-2',
      displayId: 'USR-1090',
      name: 'VBR User',
      email: 'vip@vbranalyst.com',
      phone: '+91 98765 42120',
      passwordHash: hash,
      role: UserRole.USER,
      isVip: true,
      isActive: true,
      selectedCountry: 'malaysia',
      selectedSegment: 'mpt',
      notificationsEnabled: true,
      language: 'English',
      lastLoginAt: new Date(),
      createdAt: new Date(),
      updatedAt: new Date(),
    };

    prisma.user.findFirst.mockResolvedValue(mockUser);
    prisma.user.findUniqueOrThrow.mockResolvedValue(mockUser);
    prisma.refreshToken.create.mockResolvedValue({ id: 'rt-2' });

    const res = await service.loginMobile({
      identifier: 'vip@vbranalyst.com',
      password: 'password123',
    });

    expect(res.user.isVip).toBe(true);
    expect(res.accessToken).toBeDefined();
    expect(prisma.$transaction).toHaveBeenCalledTimes(1);
  });

  it('rejects admin account on mobile login endpoint', async () => {
    const hash = await argon2.hash('admin123');
    prisma.user.findFirst.mockResolvedValue({
      id: 'adm-1',
      role: UserRole.SUPER_ADMIN,
      isActive: true,
      passwordHash: hash,
    });

    await expect(
      service.loginMobile({ identifier: 'admin@vbr.com', password: 'admin123' }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('rejects disabled admin role on admin login', async () => {
    const hash = await argon2.hash('admin123');
    prisma.user.findUnique.mockResolvedValue({
      id: 'adm-4',
      email: 'viewer@vbr.com',
      role: UserRole.VIEWER,
      isActive: true,
      passwordHash: hash,
    });
    prisma.adminRoleConfig.findUnique.mockResolvedValue({
      roleKey: UserRole.VIEWER,
      isActive: false,
    });

    await expect(
      service.loginAdmin({ email: 'viewer@vbr.com', password: 'admin123' }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('rejects invalid password on admin login', async () => {
    const hash = await argon2.hash('admin123');
    prisma.user.findUnique.mockResolvedValue({
      id: 'adm-1',
      email: 'admin@vbr.com',
      role: UserRole.SUPER_ADMIN,
      isActive: true,
      passwordHash: hash,
    });
    prisma.adminRoleConfig.findUnique.mockResolvedValue({
      roleKey: UserRole.SUPER_ADMIN,
      isActive: true,
    });

    await expect(
      service.loginAdmin({ email: 'admin@vbr.com', password: 'wrongpass' }),
    ).rejects.toThrow(UnauthorizedException);
  });
});
