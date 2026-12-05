import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { NotificationStatus } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { NotificationsQueryDto } from './dto/notifications.dto';
import { NotificationsService } from './notifications.service';

describe('NotificationsService', () => {
  const prisma = {
    notification: {
      findMany: jest.fn().mockResolvedValue([]),
      count: jest.fn().mockResolvedValue(0),
    },
  };
  const service = new NotificationsService(prisma as unknown as PrismaService);

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('allows the country alias through strict query validation', async () => {
    const query = plainToInstance(NotificationsQueryDto, { country: 'Malaysia' });
    const errors = await validate(query, {
      whitelist: true,
      forbidNonWhitelisted: true,
    });

    expect(errors).toHaveLength(0);
  });

  it('accepts the mobile country query as an audience filter', async () => {
    await service.findForMobile({ country: 'Malaysia' } as NotificationsQueryDto);

    expect(prisma.notification.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: {
          status: NotificationStatus.Sent,
          OR: [
            { audience: { equals: 'All Countries', mode: 'insensitive' } },
            { audience: { equals: 'All', mode: 'insensitive' } },
            { audience: { equals: 'Malaysia', mode: 'insensitive' } },
          ],
        },
      }),
    );
  });

  it('treats country=all as unfiltered across all audiences', async () => {
    await service.findForMobile({ country: 'all' } as NotificationsQueryDto);

    expect(prisma.notification.findMany).toHaveBeenCalledWith(
      expect.objectContaining({
        where: {
          status: NotificationStatus.Sent,
        },
      }),
    );
  });
});