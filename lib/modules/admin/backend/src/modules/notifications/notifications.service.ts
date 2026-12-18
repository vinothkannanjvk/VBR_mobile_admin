import { Injectable, Logger, NotFoundException, Optional } from '@nestjs/common';
import { Notification, NotificationStatus, Prisma } from '@prisma/client';
import { buildPaginationMeta } from '../../common/dto/pagination-query.dto';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateNotificationDto, NotificationsQueryDto, RegisterDeviceTokenDto } from './dto/notifications.dto';
import { FcmService } from './fcm.service';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly prisma: PrismaService,
    @Optional() private readonly fcmService?: FcmService,
  ) {}

  private serializeNotification(item: Notification) {
    return {
      ...item,
      subtitle: item.message,
      time: item.sentAt !== '—' ? item.sentAt : item.scheduledAt,
      scheduled_at: item.scheduledAt,
      sent_at: item.sentAt,
    };
  }

  async findForMobile(query: NotificationsQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const rawAudience = (query.audience ?? query.country)?.trim();
    const audienceLower = rawAudience?.toLowerCase() ?? '';
    const filterByAudience =
      Boolean(rawAudience) &&
      audienceLower !== 'all' &&
      audienceLower !== 'all countries';

    const where: Prisma.NotificationWhereInput = {
      status: NotificationStatus.Sent,
      ...(filterByAudience
        ? {
            OR: [
              { audience: { equals: 'All Countries', mode: 'insensitive' } },
              { audience: { equals: 'All', mode: 'insensitive' } },
              { audience: { equals: rawAudience!, mode: 'insensitive' } },
            ],
          }
        : {}),
      ...(query.search
        ? {
            OR: [
              { title: { contains: query.search, mode: 'insensitive' } },
              { message: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [rows, total] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.notification.count({ where }),
    ]);

    return {
      items: rows.map((row) => this.serializeNotification(row)),
      meta: buildPaginationMeta(total, page, limit),
    };
  }

  async findAllAdmin(query: NotificationsQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;

    const where: Prisma.NotificationWhereInput = {
      ...(query.audience && query.audience !== 'All Countries'
        ? { audience: { equals: query.audience, mode: 'insensitive' } }
        : {}),
      ...(query.status ? { status: query.status } : {}),
      ...(query.search
        ? {
            OR: [
              { title: { contains: query.search, mode: 'insensitive' } },
              { message: { contains: query.search, mode: 'insensitive' } },
              { audience: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [rows, total] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.notification.count({ where }),
    ]);

    return {
      items: rows.map((row) => this.serializeNotification(row)),
      meta: buildPaginationMeta(total, page, limit),
    };
  }

  async findOne(id: string) {
    const item = await this.prisma.notification.findUnique({ where: { id } });
    if (!item) {
      throw new NotFoundException(`Notification "${id}" not found`);
    }
    return this.serializeNotification(item);
  }

  async create(dto: CreateNotificationDto, adminName = 'Admin', adminId?: string) {
    const isScheduled = Boolean(dto.isScheduled);
    const nowFormatted = new Date().toLocaleString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    });

    const created = await this.prisma.notification.create({
      data: {
        title: dto.title.trim(),
        message: dto.message.trim(),
        audience: dto.audience || 'All Countries',
        scheduledAt: isScheduled ? dto.scheduledTime || nowFormatted : '—',
        sentAt: isScheduled ? '—' : nowFormatted,
        status: isScheduled ? NotificationStatus.Scheduled : NotificationStatus.Sent,
        iconType: dto.iconType ?? 'prediction',
        iconColor: dto.iconColor ?? '#FFD54F',
        createdById: adminId || null,
      },
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity: isScheduled
          ? `Scheduled notification (${created.title})`
          : `Sent push notification (${created.title})`,
        country: created.audience,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    if (!isScheduled && this.fcmService) {
      try {
        const pushResult = await this.fcmService.sendNotificationToAudience(created);
        return {
          ...this.serializeNotification(created),
          pushDelivery: pushResult,
        };
      } catch (err) {
        this.logger.error('Failed to dispatch FCM push notification', err as Error);
      }
    }

    return this.serializeNotification(created);
  }

  async registerDeviceToken(dto: RegisterDeviceTokenDto) {
    if (this.fcmService) {
      return this.fcmService.registerDeviceToken(dto);
    }
    return { registered: false };
  }

  async unregisterDeviceToken(token: string) {
    if (this.fcmService) {
      return this.fcmService.unregisterDeviceToken(token);
    }
    return { unregistered: false };
  }

  async remove(id: string) {
    await this.prisma.notification.delete({ where: { id } });
    return { deleted: true, id };
  }
}
