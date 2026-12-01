import { INestApplication, RequestMethod, ValidationPipe } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import { CountryCode, PublishStatus, UserRole } from '@prisma/client';
import * as argon2 from 'argon2';
import * as request from 'supertest';
import { AppModule } from '../src/app.module';
import { PrismaService } from '../src/prisma/prisma.service';

describe('VBR API (e2e)', () => {
  let app: INestApplication;
  let mobileUserHash: string;
  let adminHash: string;

  const state = {
    users: [] as Array<Record<string, any>>,
    refreshTokens: [] as Array<Record<string, any>>,
    loginLogs: [] as Array<Record<string, any>>,
    predictions: [] as Array<Record<string, any>>,
    vipNumbers: [] as Array<Record<string, any>>,
    results: [] as Array<Record<string, any>>,
    proofs: [] as Array<Record<string, any>>,
    notifications: [] as Array<Record<string, any>>,
    contents: [] as Array<Record<string, any>>,
    activityLogs: [] as Array<Record<string, any>>,
    roles: [
      {
        id: 'role-super',
        roleKey: UserRole.SUPER_ADMIN,
        roleName: 'Super Admin',
        description: 'Full access',
        isActive: true,
      },
    ],
    settings: {
      id: 'default',
      supportEmail: 'support@vbr.com',
      maintenanceMode: false,
      appVersion: '1.0.0',
      currentDateStr: '16 / 11 / 26',
      updatedAt: new Date(),
    },
  };

  const buildMockPrisma = () => ({
    $connect: jest.fn().mockResolvedValue(undefined),
    $disconnect: jest.fn().mockResolvedValue(undefined),
    $queryRaw: jest.fn().mockResolvedValue([{ '?column?': 1 }]),
    isHealthy: jest.fn().mockResolvedValue(true),
    $transaction: jest.fn(async (ops: Promise<unknown>[]) => Promise.all(ops)),
    user: {
      findFirst: jest.fn(async ({ where }: any) => {
        if (where?.OR) {
          return (
            state.users.find((u) =>
              where.OR.some(
                (cond: any) =>
                  (cond.email && u.email === cond.email) ||
                  (cond.phone && u.phone === cond.phone),
              ),
            ) || null
          );
        }
        return null;
      }),
      findUnique: jest.fn(async ({ where }: any) => {
        return (
          state.users.find(
            (u) =>
              (where.id && u.id === where.id) || (where.email && u.email === where.email),
          ) || null
        );
      }),
      findUniqueOrThrow: jest.fn(async ({ where }: any) => {
        const found = state.users.find((u) => u.id === where.id);
        if (!found) throw new Error('Not found');
        return found;
      }),
      findMany: jest.fn(async ({ where }: any) => {
        return state.users.filter((u) => (!where?.role ? true : u.role === where.role));
      }),
      count: jest.fn(async ({ where }: any) => {
        if (!where) return state.users.length;
        return state.users.filter((u) => (!where.role ? true : u.role === where.role)).length;
      }),
      create: jest.fn(async ({ data }: any) => {
        const created = {
          id: `usr-${state.users.length + 1}`,
          selectedCountry: null,
          selectedSegment: null,
          notificationsEnabled: true,
          language: 'English',
          lastLoginAt: null,
          createdAt: new Date(),
          updatedAt: new Date(),
          ...data,
        };
        state.users.push(created);
        return created;
      }),
      update: jest.fn(async ({ where, data }: any) => {
        const idx = state.users.findIndex((u) => u.id === where.id);
        state.users[idx] = { ...state.users[idx], ...data, updatedAt: new Date() };
        return state.users[idx];
      }),
    },
    refreshToken: {
      create: jest.fn(async ({ data }: any) => {
        const rt = { id: `rt-${state.refreshTokens.length + 1}`, revokedAt: null, ...data };
        state.refreshTokens.push(rt);
        return rt;
      }),
      findMany: jest.fn(async ({ where }: any) => {
        return state.refreshTokens.filter(
          (t) => t.userId === where.userId && t.revokedAt === null,
        );
      }),
      update: jest.fn(async ({ where, data }: any) => {
        const idx = state.refreshTokens.findIndex((t) => t.id === where.id);
        state.refreshTokens[idx] = { ...state.refreshTokens[idx], ...data };
        return state.refreshTokens[idx];
      }),
      updateMany: jest.fn(async () => ({ count: 1 })),
    },
    userLoginLog: {
      create: jest.fn(async ({ data }: any) => {
        state.loginLogs.push(data);
        return data;
      }),
    },
    adminRoleConfig: {
      findUnique: jest.fn(async ({ where }: any) => {
        return state.roles.find((r) => r.roleKey === where.roleKey || r.id === where.id) || null;
      }),
      findMany: jest.fn(async () => state.roles),
      update: jest.fn(async ({ where, data }: any) => {
        const idx = state.roles.findIndex((r) => r.id === where.id);
        state.roles[idx] = { ...state.roles[idx], ...data };
        return state.roles[idx];
      }),
    },
    appSettings: {
      upsert: jest.fn(async ({ update }: any) => {
        state.settings = { ...state.settings, ...update, updatedAt: new Date() };
        return state.settings;
      }),
      findUnique: jest.fn(async () => state.settings),
    },
    prediction: {
      findMany: jest.fn(async ({ where }: any) => {
        return state.predictions.filter((p) => {
          if (where?.status && p.status !== where.status) return false;
          if (where?.country && p.country !== where.country) return false;
          if (where?.segment && p.segment !== where.segment) return false;
          return true;
        });
      }),
      findUnique: jest.fn(async ({ where }: any) => {
        return state.predictions.find((p) => p.segment === where.segment) || null;
      }),
      count: jest.fn(async () => state.predictions.length),
      upsert: jest.fn(async ({ where, update, create }: any) => {
        const idx = state.predictions.findIndex((p) => p.segment === where.segment);
        if (idx >= 0) {
          state.predictions[idx] = { ...state.predictions[idx], ...update, updatedAt: new Date() };
          return state.predictions[idx];
        }
        const created = {
          id: `pred-${state.predictions.length + 1}`,
          createdAt: new Date(),
          updatedAt: new Date(),
          ...create,
        };
        state.predictions.push(created);
        return created;
      }),
      delete: jest.fn(async ({ where }: any) => {
        state.predictions = state.predictions.filter((p) => p.segment !== where.segment);
        return { segment: where.segment };
      }),
    },
    vipNumber: {
      findMany: jest.fn(async () => state.vipNumbers),
      findFirst: jest.fn(async ({ where }: any) => {
        return state.vipNumbers.find((v) => v.segment === where.segment) || null;
      }),
      count: jest.fn(async () => state.vipNumbers.length),
      upsert: jest.fn(async ({ where, update, create }: any) => {
        const idx = state.vipNumbers.findIndex(
          (v) =>
            v.segment === where.segment_type.segment && v.type === where.segment_type.type,
        );
        if (idx >= 0) {
          state.vipNumbers[idx] = { ...state.vipNumbers[idx], ...update, updatedAt: new Date() };
          return state.vipNumbers[idx];
        }
        const created = {
          id: `vip-${state.vipNumbers.length + 1}`,
          createdAt: new Date(),
          updatedAt: new Date(),
          ...create,
        };
        state.vipNumbers.push(created);
        return created;
      }),
      delete: jest.fn(async ({ where }: any) => {
        state.vipNumbers = state.vipNumbers.filter((v) => v.id !== where.id);
        return { id: where.id };
      }),
    },
    drawResult: {
      findMany: jest.fn(async () => state.results),
      count: jest.fn(async () => state.results.length),
      create: jest.fn(async ({ data }: any) => {
        const created = {
          id: `res-${state.results.length + 1}`,
          createdAt: new Date(),
          updatedAt: new Date(),
          ...data,
        };
        state.results.push(created);
        return created;
      }),
      delete: jest.fn(async ({ where }: any) => {
        state.results = state.results.filter((r) => r.id !== where.id);
        return { id: where.id };
      }),
    },
    winningProof: {
      findMany: jest.fn(async () => state.proofs),
      count: jest.fn(async () => state.proofs.length),
    },
    monthlyFollowImage: {
      findMany: jest.fn(async () => []),
    },
    monthlyFollowNumber: {
      findMany: jest.fn(async () => []),
    },
    notification: {
      findMany: jest.fn(async () => state.notifications),
      count: jest.fn(async () => state.notifications.length),
      create: jest.fn(async ({ data }: any) => {
        const created = {
          id: `notif-${state.notifications.length + 1}`,
          createdAt: new Date(),
          updatedAt: new Date(),
          ...data,
        };
        state.notifications.push(created);
        return created;
      }),
    },
    appContent: {
      findMany: jest.fn(async () => state.contents),
      findUnique: jest.fn(async ({ where }: any) => {
        return state.contents.find((c) => c.contentType === where.contentType) || null;
      }),
      upsert: jest.fn(async ({ where, update, create }: any) => {
        const idx = state.contents.findIndex((c) => c.contentType === where.contentType);
        if (idx >= 0) {
          state.contents[idx] = { ...state.contents[idx], ...update, updatedAt: new Date() };
          return state.contents[idx];
        }
        const created = {
          id: `cnt-${state.contents.length + 1}`,
          createdAt: new Date(),
          updatedAt: new Date(),
          ...create,
        };
        state.contents.push(created);
        return created;
      }),
    },
    adminActivityLog: {
      findMany: jest.fn(async () => state.activityLogs),
      create: jest.fn(async ({ data }: any) => {
        const created = { id: `log-${state.activityLogs.length + 1}`, createdAt: new Date(), ...data };
        state.activityLogs.push(created);
        return created;
      }),
    },
  });

  beforeAll(async () => {
    mobileUserHash = await argon2.hash('password123');
    adminHash = await argon2.hash('admin123');

    state.users = [
      {
        id: 'usr-demo',
        displayId: 'USR-1090',
        name: 'VBR User',
        email: 'vip@vbranalyst.com',
        phone: '+91 98765 42120',
        passwordHash: mobileUserHash,
        role: UserRole.USER,
        isVip: true,
        isActive: true,
        selectedCountry: CountryCode.malaysia,
        selectedSegment: 'mpt',
        notificationsEnabled: true,
        language: 'English',
        lastLoginAt: new Date(),
        createdAt: new Date(),
        updatedAt: new Date(),
      },
      {
        id: 'adm-super',
        displayId: 'ADM-0001',
        name: 'Admin',
        email: 'admin@vbr.com',
        phone: '+60 10-000 0001',
        passwordHash: adminHash,
        role: UserRole.SUPER_ADMIN,
        isVip: true,
        isActive: true,
        selectedCountry: null,
        selectedSegment: null,
        notificationsEnabled: true,
        language: 'English',
        lastLoginAt: new Date(),
        createdAt: new Date(),
        updatedAt: new Date(),
      },
    ];

    state.contents = [
      {
        id: 'cnt-about',
        contentType: 'about_us',
        title: 'About Us',
        content: 'VBR prediction platform.',
        logoUrl: 'assets/images/vbr_logo.png',
        createdAt: new Date(),
        updatedAt: new Date(),
      },
    ];

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PrismaService)
      .useValue(buildMockPrisma())
      .compile();

    app = moduleFixture.createNestApplication();
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        transform: true,
        forbidNonWhitelisted: true,
      }),
    );
    app.setGlobalPrefix('api/v1', {
      exclude: [
        { path: 'health', method: RequestMethod.GET },
        { path: 'health/db', method: RequestMethod.GET },
      ],
    });
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /health and /health/db return 200 OK', async () => {
    const liveness = await request(app.getHttpServer()).get('/health').expect(200);
    expect(liveness.body.status).toBe('ok');

    const readiness = await request(app.getHttpServer()).get('/health/db').expect(200);
    expect(readiness.body.database).toBe('connected');
  });

  it('GET /api/v1/content/about_us is public and returns enveloped response', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/content/about_us')
      .expect(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.title).toBe('About Us');
  });

  it('Enforces RBAC: Mobile user cannot access /admin/dashboard, Admin can upsert predictions & Mobile user can read them', async () => {
    // 1. Mobile login
    const mobileLogin = await request(app.getHttpServer())
      .post('/api/v1/auth/login')
      .send({ identifier: 'vip@vbranalyst.com', password: 'password123' })
      .expect(200);
    const mobileToken = mobileLogin.body.data.accessToken;
    expect(mobileToken).toBeDefined();

    // 2. Mobile user blocked from Admin endpoint
    await request(app.getHttpServer())
      .get('/api/v1/admin/dashboard')
      .set('Authorization', `Bearer ${mobileToken}`)
      .expect(403);

    // 3. Admin login
    const adminLogin = await request(app.getHttpServer())
      .post('/api/v1/admin/auth/login')
      .send({ email: 'admin@vbr.com', password: 'admin123' })
      .expect(200);
    const adminToken = adminLogin.body.data.accessToken;
    expect(adminToken).toBeDefined();

    // 4. Admin creates prediction
    const createdPred = await request(app.getHttpServer())
      .post('/api/v1/admin/predictions')
      .set('Authorization', `Bearer ${adminToken}`)
      .send({
        segment: 'mpt',
        country: 'malaysia',
        countryName: 'Malaysia',
        date: '16 / 11 / 26',
        baseNumbers: ['0875', '9081'],
        numbers3D: ['087', '908'],
        extra3D: '087',
        todayFocus: '9087',
        focusLabel: 'MPT',
        status: PublishStatus.Published,
      })
      .expect(201);
    expect(createdPred.body.data.todayFocus).toBe('9087');

    // 5. Mobile user reads published prediction
    const mobilePred = await request(app.getHttpServer())
      .get('/api/v1/predictions/mpt')
      .set('Authorization', `Bearer ${mobileToken}`)
      .expect(200);
    expect(mobilePred.body.data.todayFocus).toBe('9087');

    // 6. Admin reads dashboard
    const dashboard = await request(app.getHttpServer())
      .get('/api/v1/admin/dashboard')
      .set('Authorization', `Bearer ${adminToken}`)
      .expect(200);
    expect(dashboard.body.data.total_registered_users).toBe(1);
    expect(dashboard.body.data.published_predictions).toBe(1);
  });
});
