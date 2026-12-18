import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Notification } from '@prisma/client';
import { App, ServiceAccount, cert, getApp, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import * as fs from 'fs';
import * as path from 'path';
import { PrismaService } from '../../prisma/prisma.service';
import { RegisterDeviceTokenDto } from './dto/notifications.dto';

export interface PushDispatchResult {
  attempted: number;
  successCount: number;
  failureCount: number;
  skippedReason?: string;
}

const INVALID_TOKEN_ERROR_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

@Injectable()
export class FcmService implements OnModuleInit {
  private readonly logger = new Logger(FcmService.name);
  private firebaseApp: App | null = null;
  private initialized = false;

  constructor(
    private readonly configService: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  onModuleInit() {
    this.ensureInitialized();
  }

  private stripQuotes(value: string): string {
    const trimmed = value.trim();
    if (
      (trimmed.startsWith('"') && trimmed.endsWith('"')) ||
      (trimmed.startsWith("'") && trimmed.endsWith("'"))
    ) {
      return trimmed.slice(1, -1);
    }
    return trimmed;
  }

  private resolveCredential(): ServiceAccount | null {
    const rawJson = this.stripQuotes(
      this.configService.get<string>('FIREBASE_SERVICE_ACCOUNT_JSON', ''),
    );
    if (rawJson) {
      try {
        return JSON.parse(rawJson) as ServiceAccount;
      } catch (err) {
        this.logger.error('Invalid FIREBASE_SERVICE_ACCOUNT_JSON format', err as Error);
      }
    }

    const rawPath = this.stripQuotes(
      this.configService.get<string>('FIREBASE_SERVICE_ACCOUNT_PATH', ''),
    );
    if (rawPath) {
      const resolvedPath = path.resolve(rawPath);
      if (fs.existsSync(resolvedPath)) {
        try {
          const fileContent = fs.readFileSync(resolvedPath, 'utf8');
          return JSON.parse(fileContent) as ServiceAccount;
        } catch (err) {
          this.logger.error(`Failed to read Firebase credentials from ${resolvedPath}`, err as Error);
        }
      } else {
        this.logger.warn(`FIREBASE_SERVICE_ACCOUNT_PATH does not exist: ${resolvedPath}`);
      }
    }

    const projectId = this.stripQuotes(
      this.configService.get<string>('FIREBASE_PROJECT_ID', ''),
    );
    const clientEmail = this.stripQuotes(
      this.configService.get<string>('FIREBASE_CLIENT_EMAIL', ''),
    );
    const rawPrivateKey = this.stripQuotes(
      this.configService.get<string>('FIREBASE_PRIVATE_KEY', ''),
    );
    if (projectId && clientEmail && rawPrivateKey) {
      return {
        projectId,
        clientEmail,
        privateKey: rawPrivateKey.replace(/\\n/g, '\n'),
      };
    }

    return null;
  }

  ensureInitialized(): boolean {
    if (this.initialized && this.firebaseApp) {
      return true;
    }

    if (getApps().length > 0) {
      this.firebaseApp = getApp();
      this.initialized = true;
      return true;
    }

    const serviceAccount = this.resolveCredential();
    if (!serviceAccount) {
      this.logger.warn(
        'Firebase Admin SDK credentials not configured. Push notifications will be saved to DB only.',
      );
      return false;
    }

    try {
      this.firebaseApp = initializeApp({
        credential: cert(serviceAccount),
      });
      this.initialized = true;
      this.logger.log(
        `Firebase Admin SDK initialized (project: ${(serviceAccount as { project_id?: string }).project_id ?? serviceAccount.projectId ?? 'configured'})`,
      );
      return true;
    } catch (err) {
      this.logger.error('Failed to initialize Firebase Admin SDK', err as Error);
      return false;
    }
  }

  async registerDeviceToken(dto: RegisterDeviceTokenDto) {
    const cleanToken = dto.token.trim();
    const platform = (dto.platform ?? 'android').toLowerCase();
    const country = dto.country?.trim() ? dto.country.trim().toLowerCase() : null;

    let validUserId: string | null = null;
    if (dto.userId?.trim()) {
      const existingUser = await this.prisma.user.findUnique({
        where: { id: dto.userId.trim() },
        select: { id: true },
      });
      validUserId = existingUser?.id ?? null;
    }

    const saved = await this.prisma.deviceToken.upsert({
      where: { token: cleanToken },
      update: {
        platform,
        country,
        ...(validUserId ? { userId: validUserId } : {}),
        isActive: true,
        lastSeenAt: new Date(),
      },
      create: {
        token: cleanToken,
        platform,
        country,
        userId: validUserId,
        isActive: true,
        lastSeenAt: new Date(),
      },
    });

    return {
      registered: true,
      id: saved.id,
      platform: saved.platform,
      country: saved.country,
    };
  }

  async unregisterDeviceToken(token: string) {
    const cleanToken = token.trim();
    if (!cleanToken) {
      return { unregistered: false };
    }
    await this.prisma.deviceToken.updateMany({
      where: { token: cleanToken },
      data: { isActive: false },
    });
    return { unregistered: true };
  }

  protected getMessagingInstance() {
    return getMessaging(this.firebaseApp ?? undefined);
  }

  async sendNotificationToAudience(notification: Notification): Promise<PushDispatchResult> {
    if (!this.ensureInitialized() || !this.firebaseApp) {
      return {
        attempted: 0,
        successCount: 0,
        failureCount: 0,
        skippedReason: 'firebase_not_configured',
      };
    }

    const rawAudience = notification.audience?.trim() ?? '';
    const lowerAudience = rawAudience.toLowerCase();
    const targetAll = !rawAudience || lowerAudience === 'all' || lowerAudience === 'all countries';

    const deviceRows = await this.prisma.deviceToken.findMany({
      where: {
        isActive: true,
        ...(targetAll
          ? {}
          : {
              OR: [
                { country: { equals: rawAudience, mode: 'insensitive' } },
                { country: null },
              ],
            }),
      },
      select: { token: true },
    });

    const uniqueTokens = Array.from(new Set(deviceRows.map((d) => d.token).filter(Boolean)));
    if (uniqueTokens.length === 0) {
      this.logger.log(`No active FCM tokens for audience="${notification.audience}"; skipping push.`);
      return {
        attempted: 0,
        successCount: 0,
        failureCount: 0,
        skippedReason: 'no_active_tokens',
      };
    }

    const messaging = this.getMessagingInstance();
    let successCount = 0;
    let failureCount = 0;
    const invalidTokens: string[] = [];

    for (let i = 0; i < uniqueTokens.length; i += 500) {
      const chunk = uniqueTokens.slice(i, i + 500);
      try {
        const batchResponse = await messaging.sendEachForMulticast({
          tokens: chunk,
          notification: {
            title: notification.title,
            body: notification.message,
          },
          android: {
            priority: 'high',
            notification: {
              channelId: 'vbr_push_notifications',
              sound: 'default',
              clickAction: 'FLUTTER_NOTIFICATION_CLICK',
              tag: notification.id,
            },
          },
          data: {
            notificationId: notification.id,
            title: notification.title,
            message: notification.message,
            audience: notification.audience,
            route: '/notifications',
            iconType: notification.iconType,
            iconColor: notification.iconColor,
            sentAt: notification.sentAt,
            click_action: 'FLUTTER_NOTIFICATION_CLICK',
          },
        });

        successCount += batchResponse.successCount;
        failureCount += batchResponse.failureCount;

        batchResponse.responses.forEach((resp, idx) => {
          if (!resp.success && resp.error) {
            const code = resp.error.code;
            if (INVALID_TOKEN_ERROR_CODES.has(code)) {
              invalidTokens.push(chunk[idx]);
            } else {
              this.logger.warn(`FCM delivery error for token #${i + idx}: ${code} - ${resp.error.message}`);
            }
          }
        });
      } catch (err) {
        failureCount += chunk.length;
        this.logger.error('FCM multicast batch dispatch failed', err as Error);
      }
    }

    if (invalidTokens.length > 0) {
      await this.prisma.deviceToken.updateMany({
        where: { token: { in: invalidTokens } },
        data: { isActive: false },
      });
      this.logger.log(`Deactivated ${invalidTokens.length} unregistered/invalid FCM token(s).`);
    }

    this.logger.log(
      `FCM dispatch for "${notification.title}" (${notification.audience}): attempted=${uniqueTokens.length}, success=${successCount}, failure=${failureCount}`,
    );

    return {
      attempted: uniqueTokens.length,
      successCount,
      failureCount,
    };
  }
}
