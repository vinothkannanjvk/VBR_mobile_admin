import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { User, UserRole } from '@prisma/client';
import * as argon2 from 'argon2';
import * as crypto from 'crypto';
import { PrismaService } from '../../prisma/prisma.service';
import { AdminLoginDto, ForgotPasswordDto, RefreshTokenDto, ResetPasswordDto } from './dto/auth-actions.dto';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';
import { JwtPayload } from './strategies/jwt.strategy';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
  ) {}

  private normalizePhone(raw: string): string {
    return raw.trim().replace(/[\s\-()]/g, '');
  }

  private sanitizeUser(user: User) {
    return {
      id: user.id,
      displayId: user.displayId,
      name: user.name,
      email: user.email,
      phone: user.phone,
      role: user.role,
      isVip: user.isVip,
      selectedCountry: user.selectedCountry,
      selectedSegment: user.selectedSegment,
      notificationsEnabled: user.notificationsEnabled,
      language: user.language,
      lastLoginAt: user.lastLoginAt,
      createdAt: user.createdAt,
    };
  }

  private async generateTokenPair(user: User) {
    const accessSecret = this.configService.get<string>(
      'JWT_ACCESS_SECRET',
      'dev-access-secret-change-me',
    );
    const accessExpiresIn = this.configService.get<string>('JWT_ACCESS_EXPIRES_IN', '15m');
    const refreshSecret = this.configService.get<string>(
      'JWT_REFRESH_SECRET',
      'dev-refresh-secret-change-me',
    );
    const refreshExpiresIn = this.configService.get<string>('JWT_REFRESH_EXPIRES_IN', '7d');

    const basePayload = {
      sub: user.id,
      email: user.email,
      role: user.role,
      displayId: user.displayId,
    };

    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(
        { ...basePayload, tokenType: 'access' } satisfies JwtPayload,
        { secret: accessSecret, expiresIn: accessExpiresIn },
      ),
      this.jwtService.signAsync(
        { ...basePayload, tokenType: 'refresh' } satisfies JwtPayload,
        { secret: refreshSecret, expiresIn: refreshExpiresIn },
      ),
    ]);

    const tokenHash = await argon2.hash(refreshToken);
    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);

    await this.prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash,
        expiresAt,
      },
    });

    return { accessToken, refreshToken };
  }

  private async recordLogin(userId: string, ipAddress?: string, userAgent?: string) {
    const now = new Date();
    await this.prisma.$transaction([
      this.prisma.user.update({
        where: { id: userId },
        data: { lastLoginAt: now },
      }),
      this.prisma.userLoginLog.create({
        data: {
          userId,
          ipAddress: ipAddress || null,
          userAgent: userAgent || null,
          loggedInAt: now,
        },
      }),
    ]);
  }

  async register(dto: RegisterDto) {
    if (dto.agreeToTerms === false) {
      throw new BadRequestException(
        'Please agree to the Terms and Conditions and Privacy Policy',
      );
    }

    const email = dto.email.trim().toLowerCase();
    const phone = dto.phone.trim();
    const normalizedPhone = this.normalizePhone(phone);

    const existing = await this.prisma.user.findFirst({
      where: {
        OR: [{ email }, { phone }, { phone: normalizedPhone }],
      },
    });
    if (existing) {
      throw new ConflictException('An account with this email or mobile number already exists.');
    }

    const userCount = await this.prisma.user.count();
    const displayId = `USR-${1100 + userCount + 1}`;
    const passwordHash = await argon2.hash(dto.password);

    const user = await this.prisma.user.create({
      data: {
        displayId,
        name: dto.fullName.trim(),
        email,
        phone,
        passwordHash,
        role: UserRole.USER,
        isVip: false,
        isActive: true,
      },
    });

    const tokens = await this.generateTokenPair(user);

    return {
      message: 'Account created successfully! Please login.',
      user: {
        ...this.sanitizeUser(user),
        token: tokens.accessToken,
      },
      token: tokens.accessToken,
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    };
  }

  async loginMobile(dto: LoginDto, ipAddress?: string, userAgent?: string) {
    const cleanId = (dto.identifier ?? dto.email ?? '').trim();
    if (!cleanId) {
      throw new BadRequestException('Email or mobile number is required.');
    }
    const normalizedPhone = this.normalizePhone(cleanId);

    const user = await this.prisma.user.findFirst({
      where: {
        OR: [
          { email: cleanId.toLowerCase() },
          { phone: cleanId },
          { phone: normalizedPhone },
        ],
      },
    });

    if (!user || !user.isActive) {
      throw new UnauthorizedException('Invalid email/mobile number or password.');
    }

    if (user.role !== UserRole.USER) {
      throw new ForbiddenException('Admin accounts must sign in through the Admin Portal.');
    }

    const passwordValid = await argon2.verify(user.passwordHash, dto.password);
    if (!passwordValid) {
      throw new UnauthorizedException('Invalid email/mobile number or password.');
    }

    await this.recordLogin(user.id, ipAddress, userAgent);
    const updatedUser = await this.prisma.user.findUniqueOrThrow({ where: { id: user.id } });
    const tokens = await this.generateTokenPair(updatedUser);

    return {
      message: 'Login successful',
      user: {
        ...this.sanitizeUser(updatedUser),
        token: tokens.accessToken,
      },
      token: tokens.accessToken,
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    };
  }

  async loginAdmin(dto: AdminLoginDto, ipAddress?: string, userAgent?: string) {
    const email = dto.email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });

    if (!user || !user.isActive || user.role === UserRole.USER) {
      throw new UnauthorizedException('Invalid administrator credentials.');
    }

    const roleConfig = await this.prisma.adminRoleConfig.findUnique({
      where: { roleKey: user.role },
    });
    if (roleConfig && !roleConfig.isActive) {
      throw new ForbiddenException('This administrator role is currently disabled.');
    }

    const passwordValid = await argon2.verify(user.passwordHash, dto.password);
    if (!passwordValid) {
      throw new UnauthorizedException('Invalid administrator credentials.');
    }

    await this.recordLogin(user.id, ipAddress, userAgent);
    const updatedUser = await this.prisma.user.findUniqueOrThrow({ where: { id: user.id } });
    const tokens = await this.generateTokenPair(updatedUser);

    return {
      message: 'Admin login successful',
      admin: this.sanitizeUser(updatedUser),
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    };
  }

  async refreshTokens(dto: RefreshTokenDto) {
    const refreshSecret = this.configService.get<string>(
      'JWT_REFRESH_SECRET',
      'dev-refresh-secret-change-me',
    );

    let payload: JwtPayload;
    try {
      payload = await this.jwtService.verifyAsync<JwtPayload>(dto.refreshToken, {
        secret: refreshSecret,
      });
    } catch {
      throw new UnauthorizedException('Invalid or expired refresh token.');
    }

    if (payload.tokenType !== 'refresh') {
      throw new UnauthorizedException('Invalid token type.');
    }

    const user = await this.prisma.user.findUnique({ where: { id: payload.sub } });
    if (!user || !user.isActive) {
      throw new UnauthorizedException('Account is inactive or missing.');
    }

    const activeTokens = await this.prisma.refreshToken.findMany({
      where: {
        userId: user.id,
        revokedAt: null,
        expiresAt: { gt: new Date() },
      },
      orderBy: { createdAt: 'desc' },
      take: 10,
    });

    let matchedTokenId: string | null = null;
    for (const candidate of activeTokens) {
      if (await argon2.verify(candidate.tokenHash, dto.refreshToken)) {
        matchedTokenId = candidate.id;
        break;
      }
    }

    if (!matchedTokenId) {
      throw new UnauthorizedException('Refresh token has been revoked or expired.');
    }

    await this.prisma.refreshToken.update({
      where: { id: matchedTokenId },
      data: { revokedAt: new Date() },
    });

    const tokens = await this.generateTokenPair(user);
    return {
      user: this.sanitizeUser(user),
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    };
  }

  async logout(userId: string, refreshToken?: string) {
    if (refreshToken) {
      const tokens = await this.prisma.refreshToken.findMany({
        where: { userId, revokedAt: null },
      });
      for (const token of tokens) {
        if (await argon2.verify(token.tokenHash, refreshToken)) {
          await this.prisma.refreshToken.update({
            where: { id: token.id },
            data: { revokedAt: new Date() },
          });
        }
      }
    } else {
      await this.prisma.refreshToken.updateMany({
        where: { userId, revokedAt: null },
        data: { revokedAt: new Date() },
      });
    }

    return { message: 'Logged out successfully' };
  }

  async forgotPassword(dto: ForgotPasswordDto) {
    const cleanId = (dto.identifier ?? dto.email ?? '').trim();
    if (!cleanId) {
      throw new BadRequestException('Email or mobile number is required.');
    }
    const normalizedPhone = this.normalizePhone(cleanId);

    const user = await this.prisma.user.findFirst({
      where: {
        OR: [
          { email: cleanId.toLowerCase() },
          { phone: cleanId },
          { phone: normalizedPhone },
        ],
      },
    });

    if (user) {
      const rawToken = crypto.randomBytes(24).toString('hex');
      const tokenHash = crypto.createHash('sha256').update(rawToken).digest('hex');
      const expiresAt = new Date(Date.now() + 30 * 60 * 1000);

      await this.prisma.user.update({
        where: { id: user.id },
        data: {
          resetTokenHash: tokenHash,
          resetTokenExpiresAt: expiresAt,
        },
      });
    }

    return {
      message: `Password reset instructions sent if ${cleanId} is registered.`,
    };
  }

  async resetPassword(dto: ResetPasswordDto) {
    const tokenHash = crypto.createHash('sha256').update(dto.token).digest('hex');
    const user = await this.prisma.user.findFirst({
      where: {
        resetTokenHash: tokenHash,
        resetTokenExpiresAt: { gt: new Date() },
      },
    });

    if (!user) {
      throw new BadRequestException('Invalid or expired password reset token.');
    }

    const passwordHash = await argon2.hash(dto.newPassword);
    await this.prisma.user.update({
      where: { id: user.id },
      data: {
        passwordHash,
        resetTokenHash: null,
        resetTokenExpiresAt: null,
      },
    });

    return { message: 'Password has been reset successfully.' };
  }

  async getProfile(userId: string) {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    return this.sanitizeUser(user);
  }
}
