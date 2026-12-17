import { RequestMethod, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import * as compression from 'compression';
import { NextFunction, Request, Response } from 'express';
import * as fs from 'fs';
import helmet from 'helmet';
import * as path from 'path';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  app.set('trust proxy', 1);
  const configService = app.get(ConfigService);

  const port = Number(configService.get<number>('PORT', 4000));
  const apiPrefix = configService.get<string>('API_PREFIX', 'api/v1');
  const appName = configService.get<string>('APP_NAME', 'VBR');
  const appDisplayName = configService.get<string>('APP_DISPLAY_NAME', 'VBR');
  const localUploadDir = configService.get<string>('LOCAL_UPLOAD_DIR', './uploads');
  const rawBasePath = configService.get<string>('BASE_PATH', '/vbr');
  const cleanBasePath =
    rawBasePath && rawBasePath !== '/' ? `/${rawBasePath.replace(/^\/+|\/+$/g, '')}` : '';
  const swaggerProdServer = configService.get<string>(
    'SWAGGER_PRODUCTION_SERVER_URL',
    `https://hfa.ryr.mybluehost.me${cleanBasePath}`,
  );
  const swaggerDirectServer = configService.get<string>(
    'SWAGGER_DIRECT_SERVER_URL',
    `http://50.6.44.110${cleanBasePath}`,
  );

  // Security & compression middleware (CSP disabled so Swagger works cleanly on HTTP and HTTPS)
  app.use(
    helmet({
      contentSecurityPolicy: false,
      crossOriginResourcePolicy: { policy: 'cross-origin' },
    }),
  );
  app.use(compression());

  // Configurable CORS
  const rawCors = configService.get<string>(
    'CORS_ORIGINS',
    'https://hfa.ryr.mybluehost.me,http://50.6.44.110,https://50.6.44.110,http://hfa.ryr.mybluehost.me,http://localhost:3000,http://localhost:3002,http://localhost:4000,http://localhost:4002',
  );
  const corsOrigins =
    rawCors.trim() === '*'
      ? true
      : rawCors
          .split(',')
          .map((origin) => origin.trim())
          .filter(Boolean);

  app.enableCors({
    origin: corsOrigins,
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'Accept', 'X-Admin-Client'],
  });

  // Global validation pipe
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
      transformOptions: { enableImplicitConversion: true },
    }),
  );

  // Static fallback serving for locally uploaded files
  app.useStaticAssets(path.resolve(localUploadDir), {
    prefix: '/uploads',
  });

  // Serve bundled Flutter Web Admin Panel from ./public if present
  const publicDir = path.resolve(process.cwd(), 'public');
  if (fs.existsSync(publicDir)) {
    app.useStaticAssets(publicDir);
  }

  // Global prefix excluding liveness/readiness health endpoints & public uploaded assets
  app.setGlobalPrefix(apiPrefix, {
    exclude: [
      { path: 'health', method: RequestMethod.GET },
      { path: 'health/db', method: RequestMethod.GET },
      { path: 'uploads/asset/:id', method: RequestMethod.GET },
      { path: 'uploads/asset/:id/:filename', method: RequestMethod.GET },
    ],
  });

  // Swagger / OpenAPI setup
  const swaggerConfig = new DocumentBuilder()
    .setTitle(`${appDisplayName} API`)
    .setDescription(
      `${appDisplayName} Backend API for Mobile App and Admin Panel (${appName})`,
    )
    .setVersion('1.0.0')
    .addBearerAuth(
      {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'JWT',
        name: 'Authorization',
        description: 'Enter JWT access token',
        in: 'header',
      },
      'JWT-auth',
    )
    .addServer(swaggerProdServer, 'VPS HTTPS (/vbr)')
    .addServer(swaggerDirectServer, 'VPS HTTP (/vbr)')
    .addServer(`http://localhost:${port}`, 'Local Development')
    .build();

  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup('api/docs', app, document, {
    swaggerOptions: {
      persistAuthorization: true,
    },
    customSiteTitle: `${appDisplayName} API Docs`,
  });

  // Convenience redirects for /docs and /swagger -> <prefix>/api/docs
  const expressApp = app.getHttpAdapter().getInstance();
  expressApp.get(['/docs', '/swagger'], (req: Request, res: Response) => {
    const forwardedPrefix = req.headers['x-forwarded-prefix'];
    const rawPrefix =
      typeof forwardedPrefix === 'string' && forwardedPrefix.trim()
        ? forwardedPrefix
        : cleanBasePath;
    const prefix =
      rawPrefix && rawPrefix !== '/' ? `/${rawPrefix.replace(/^\/+|\/+$/g, '')}` : '';
    res.redirect(302, `${prefix}/api/docs`);
  });

  // SPA fallback for Flutter Web Admin routes
  if (fs.existsSync(publicDir)) {
    const indexHtmlPath = path.join(publicDir, 'index.html');
    const apiPathPrefix = `/${apiPrefix}`;
    expressApp.use((req: Request, res: Response, next: NextFunction) => {
      if (req.method !== 'GET') return next();
      if (
        req.path.startsWith(apiPathPrefix) ||
        req.path.startsWith('/api/docs') ||
        req.path.startsWith('/health') ||
        req.path.startsWith('/uploads')
      ) {
        return next();
      }
      if (path.extname(req.path)) return next();
      if (fs.existsSync(indexHtmlPath)) {
        return res.sendFile(indexHtmlPath);
      }
      return next();
    });
  }

  app.enableShutdownHooks();
  await app.listen(port, '0.0.0.0');
  console.log(`${appDisplayName} API listening on http://0.0.0.0:${port}/${apiPrefix}`);
}

void bootstrap();
