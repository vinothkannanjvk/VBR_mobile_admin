import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Request, Response } from 'express';
import { Observable } from 'rxjs';
import { map } from 'rxjs/operators';

export interface ApiEnvelope<T> {
  success: boolean;
  statusCode: number;
  data: T;
  timestamp: string;
  path: string;
}

@Injectable()
export class TransformInterceptor<T> implements NestInterceptor<T, ApiEnvelope<T> | T> {
  intercept(context: ExecutionContext, next: CallHandler<T>): Observable<ApiEnvelope<T> | T> {
    const http = context.switchToHttp();
    const request = http.getRequest<Request>();
    const response = http.getResponse<Response>();

    // Health endpoints return lightweight probe payloads directly
    if (request.path === '/health' || request.path === '/health/db') {
      return next.handle();
    }

    return next.handle().pipe(
      map((data) => {
        // Keep mobile list endpoints returning bare arrays for installed mobile APK compatibility
        // while keeping enveloped `{ success, statusCode, data }` for objects and admin routes.
        if (Array.isArray(data) && !request.path.includes('/admin/')) {
          return data as unknown as T;
        }
        const topLevel =
          data !== null &&
          typeof data === 'object' &&
          !Array.isArray(data) &&
          !Buffer.isBuffer(data)
            ? (data as Record<string, unknown>)
            : {};
        return {
          ...topLevel,
          success: true,
          statusCode: response.statusCode,
          data,
          timestamp: new Date().toISOString(),
          path: request.originalUrl || request.url,
        };
      }),
    );
  }
}
