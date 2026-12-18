import { ConfigService } from '@nestjs/config';
import { NotificationStatus } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { FcmService } from './fcm.service';
import { NotificationsService } from './notifications.service';

describe('FcmService & Push Notifications', () => {
  const sendEachForMulticast = jest.fn();
  const mockPrisma = {
    user: {
      findUnique: jest.fn(),
    },
    deviceToken: {
      upsert: jest.fn(),
      findMany: jest.fn(),
      updateMany: jest.fn(),
    },
    notification: {
      create: jest.fn(),
      findMany: jest.fn(),
      count: jest.fn(),
    },
    adminActivityLog: {
      create: jest.fn(),
    },
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('registers and updates FCM token with validated userId and lowercased country', async () => {
    const config = new ConfigService({});
    const fcm = new FcmService(config, mockPrisma as unknown as PrismaService);

    mockPrisma.user.findUnique.mockResolvedValue({ id: 'user-1' });
    mockPrisma.deviceToken.upsert.mockResolvedValue({
      id: 'tok-1',
      platform: 'android',
      country: 'malaysia',
    });

    const result = await fcm.registerDeviceToken({
      token: '  fcm_token_abc  ',
      platform: 'android',
      country: 'Malaysia',
      userId: 'user-1',
    });

    expect(result).toEqual({
      registered: true,
      id: 'tok-1',
      platform: 'android',
      country: 'malaysia',
    });
    expect(mockPrisma.deviceToken.upsert).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { token: 'fcm_token_abc' },
        create: expect.objectContaining({
          token: 'fcm_token_abc',
          country: 'malaysia',
          userId: 'user-1',
          isActive: true,
        }),
      }),
    );
  });

  it('dispatches multicast push notification and deactivates permanently invalid tokens', async () => {
    const config = new ConfigService({});
    const fcm = new FcmService(config, mockPrisma as unknown as PrismaService);

    (fcm as unknown as { initialized: boolean; firebaseApp: unknown }).initialized = true;
    (fcm as unknown as { firebaseApp: unknown }).firebaseApp = {};
    jest
      .spyOn(fcm as unknown as { getMessagingInstance: () => unknown }, 'getMessagingInstance')
      .mockReturnValue({ sendEachForMulticast });

    mockPrisma.deviceToken.findMany.mockResolvedValue([
      { token: 'valid_token_1' },
      { token: 'stale_token_2' },
    ]);

    sendEachForMulticast.mockResolvedValue({
      successCount: 1,
      failureCount: 1,
      responses: [
        { success: true },
        {
          success: false,
          error: {
            code: 'messaging/registration-token-not-registered',
            message: 'Requested entity was not found.',
          },
        },
      ],
    });

    const notification = {
      id: 'notif-1',
      title: 'Live 4D Update',
      message: 'Check today prediction 8899',
      audience: 'Malaysia',
      scheduledAt: '—',
      sentAt: '18 Dec 2026, 04:30 PM',
      status: NotificationStatus.Sent,
      iconType: 'prediction',
      iconColor: '#FFD54F',
      createdById: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    };

    const result = await fcm.sendNotificationToAudience(notification);

    expect(result).toEqual({
      attempted: 2,
      successCount: 1,
      failureCount: 1,
    });
    expect(sendEachForMulticast).toHaveBeenCalledWith(
      expect.objectContaining({
        tokens: ['valid_token_1', 'stale_token_2'],
        notification: {
          title: 'Live 4D Update',
          body: 'Check today prediction 8899',
        },
        android: expect.objectContaining({
          priority: 'high',
          notification: expect.objectContaining({
            channelId: 'vbr_push_notifications',
            sound: 'default',
            tag: 'notif-1',
          }),
        }),
        data: expect.objectContaining({
          notificationId: 'notif-1',
          route: '/notifications',
          title: 'Live 4D Update',
          message: 'Check today prediction 8899',
        }),
      }),
    );
    expect(mockPrisma.deviceToken.updateMany).toHaveBeenCalledWith({
      where: { token: { in: ['stale_token_2'] } },
      data: { isActive: false },
    });
  });

  it('NotificationsService triggers immediate FCM push on create when not scheduled', async () => {
    const mockFcm = {
      sendNotificationToAudience: jest.fn().mockResolvedValue({
        attempted: 1,
        successCount: 1,
        failureCount: 0,
      }),
    } as unknown as FcmService;

    const service = new NotificationsService(
      mockPrisma as unknown as PrismaService,
      mockFcm,
    );

    mockPrisma.notification.create.mockResolvedValue({
      id: 'notif-2',
      title: 'VIP Alert',
      message: 'New VIP update posted',
      audience: 'All Countries',
      scheduledAt: '—',
      sentAt: '18 Dec 2026, 04:31 PM',
      status: NotificationStatus.Sent,
      iconType: 'vip',
      iconColor: '#FFD54F',
      createdById: 'admin-1',
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    mockPrisma.adminActivityLog.create.mockResolvedValue({});

    const res = await service.create(
      {
        title: 'VIP Alert',
        message: 'New VIP update posted',
        audience: 'All Countries',
      },
      'Admin',
      'admin-1',
    );

    expect(mockFcm.sendNotificationToAudience).toHaveBeenCalledTimes(1);
    expect(res.title).toBe('VIP Alert');
  });
});
