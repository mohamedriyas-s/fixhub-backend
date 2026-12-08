import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import type { Request, Response } from 'express';

import { AppModule } from './app.module';
import { DELETE_ACCOUNT_HTML, PRIVACY_POLICY_HTML } from './common/legal/legal-pages';
import { createValidationPipe } from './common/pipes/validation.pipe';

// eslint-disable-next-line @typescript-eslint/no-require-imports
const compression = require('compression') as typeof import('compression');

// eslint-disable-next-line @typescript-eslint/no-require-imports
const helmet = require('helmet') as typeof import('helmet').default;

// eslint-disable-next-line @typescript-eslint/no-require-imports
const cookieParser = require('cookie-parser') as typeof import('cookie-parser');

async function bootstrap() {
  const app = await NestFactory.create(AppModule, {
    bufferLogs: true,
    rawBody: true,
  });

  const configService = app.get(ConfigService);
  const port = configService.get<number>('port', 3000);
  const apiPrefix = configService.get<string>('apiPrefix', 'api');
  const apiVersion = configService.get<string>('apiVersion', 'v1');

  // Trust first reverse-proxy hop (Render / load balancer) so req.ip reflects the real client IP
  const expressApp = app.getHttpAdapter().getInstance();
  if (typeof expressApp?.set === 'function') {
    expressApp.set('trust proxy', 1);
  }

  // Global prefix: /api/v1
  app.setGlobalPrefix(`${apiPrefix}/${apiVersion}`);

  // Security
  app.use(helmet());
  app.use(compression());
  app.use(cookieParser());

  // CORS
  const corsOrigins = configService.get<string[]>('cors.origins', [
    'http://localhost:3001',
    'https://fixhub-admin-neon.vercel.app',
    'https://admin.helptab.in',
  ]);
  app.enableCors({
    origin: (origin: string, callback: (err: Error | null, allow?: boolean) => void) => {
      if (
        !origin ||
        corsOrigins.includes(origin) ||
        origin === 'https://admin.helptab.in' ||
        origin.endsWith('.vercel.app') ||
        origin.endsWith('.onrender.com') ||
        origin.endsWith('.trycloudflare.com') ||
        origin.endsWith('.ngrok-free.app') ||
        origin.includes('localhost') ||
        origin.includes('127.0.0.1') ||
        origin.includes('10.0.2.2') ||
        origin.includes('192.168.')
      ) {
        return callback(null, true);
      }
      return callback(null, false);
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'ngrok-skip-browser-warning'],
  });

  // Validation
  app.useGlobalPipes(createValidationPipe());

  // Swagger
  const swaggerConfig = new DocumentBuilder()
    .setTitle('FixHub API')
    .setDescription('Hyperlocal Electrical & Home Appliance Repair Platform API')
    .setVersion('1.0')
    .addBearerAuth()
    .addTag('Auth', 'Authentication & OTP')
    .addTag('Catalog', 'Public category & service catalog')
    .addTag('Admin Catalog', 'Admin category & service management')
    .addTag('Service Areas', 'Public service area coverage')
    .addTag('Admin Service Areas', 'Admin service area management')
    .addTag('Users', 'Authenticated user management')
    .addTag('Customer', 'Customer profile & addresses')
    .addTag('Technician', 'Technician profile & job management')
    .addTag('Bookings', 'Booking lifecycle')
    .addTag('Admin Bookings', 'Admin booking queries')
    .addTag('Payments', 'Payment processing')
    .addTag('Notifications', 'Push notifications')
    .addTag('Admin', 'Admin panel operations')
    .addTag('Reporting', 'Reports & analytics')
    .build();

  const document = SwaggerModule.createDocument(app, swaggerConfig);
  SwaggerModule.setup(`${apiPrefix}/docs`, app, document, {
    swaggerOptions: {
      persistAuthorization: true,
    },
  });

  // Root and health endpoints for cloud hosting (Render, AWS, etc.)
  const httpAdapter = app.getHttpAdapter();
  httpAdapter.get('/', (_req: Request, res: Response) =>
    res.status(200).json({ status: 'ok', service: 'fixhub-api' }),
  );
  httpAdapter.get('/health', (_req: Request, res: Response) =>
    res.status(200).json({ status: 'ok', service: 'fixhub-api' }),
  );
  httpAdapter.get('/privacy-policy', (_req: Request, res: Response) =>
    res.status(200).type('text/html; charset=utf-8').send(PRIVACY_POLICY_HTML),
  );
  httpAdapter.get('/delete-account', (_req: Request, res: Response) =>
    res.status(200).type('text/html; charset=utf-8').send(DELETE_ACCOUNT_HTML),
  );
  httpAdapter.head('/', (_req: Request, res: Response) => res.status(200).end());

  await app.listen(port);

  const logger = new Logger('Bootstrap');
  logger.log(`🚀 FixHub API running on http://localhost:${port}/${apiPrefix}/${apiVersion}`);
  logger.log(`📚 Swagger docs at http://localhost:${port}/${apiPrefix}/docs`);
}

bootstrap();
