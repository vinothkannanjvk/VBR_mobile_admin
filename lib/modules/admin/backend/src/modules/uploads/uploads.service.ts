import { BlobServiceClient } from '@azure/storage-blob';
import { BadRequestException, Injectable, Logger, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as fs from 'fs/promises';
import * as path from 'path';
import { v4 as uuidv4 } from 'uuid';
import { PrismaService } from '../../prisma/prisma.service';

const MIME_ALIASES: Record<string, string> = {
  'image/jpg': 'image/jpeg',
  'image/pjpeg': 'image/jpeg',
  'image/x-png': 'image/png',
};

const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/png',
  'image/webp',
  'application/pdf',
]);

const EXT_TO_MIME: Record<string, string> = {
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.png': 'image/png',
  '.webp': 'image/webp',
  '.pdf': 'application/pdf',
};

const MIME_TO_EXT: Record<string, string> = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'application/pdf': '.pdf',
};

const GENERIC_BINARY_MIMES = new Set([
  '',
  'application/octet-stream',
  'binary/octet-stream',
]);

function detectMimeFromBuffer(buffer?: Buffer): string | null {
  if (!buffer || buffer.length < 4) return null;
  // JPEG: FF D8 FF
  if (buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
    return 'image/jpeg';
  }
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (
    buffer.length >= 8 &&
    buffer[0] === 0x89 &&
    buffer[1] === 0x50 &&
    buffer[2] === 0x4e &&
    buffer[3] === 0x47 &&
    buffer[4] === 0x0d &&
    buffer[5] === 0x0a &&
    buffer[6] === 0x1a &&
    buffer[7] === 0x0a
  ) {
    return 'image/png';
  }
  // WebP: RIFF....WEBP
  if (
    buffer.length >= 12 &&
    buffer.subarray(0, 4).toString('ascii') === 'RIFF' &&
    buffer.subarray(8, 12).toString('ascii') === 'WEBP'
  ) {
    return 'image/webp';
  }
  // PDF: %PDF-
  if (buffer.subarray(0, 4).toString('ascii') === '%PDF') {
    return 'application/pdf';
  }
  return null;
}

function resolveValidatedMimeType(file: Express.Multer.File): string {
  const rawMime = (file.mimetype || '').toLowerCase().split(';')[0].trim();
  const mappedMime = MIME_ALIASES[rawMime] ?? rawMime;
  if (ALLOWED_MIME_TYPES.has(mappedMime)) {
    return mappedMime;
  }

  if (GENERIC_BINARY_MIMES.has(mappedMime)) {
    const byBytes = detectMimeFromBuffer(file.buffer);
    if (byBytes && ALLOWED_MIME_TYPES.has(byBytes)) {
      return byBytes;
    }
    const ext = path.extname(file.originalname || '').toLowerCase();
    const byExt = EXT_TO_MIME[ext];
    if (byExt && ALLOWED_MIME_TYPES.has(byExt)) {
      return byExt;
    }
  }

  throw new BadRequestException(
    `Unsupported format "${file.mimetype || 'unknown'}". Allowed: JPG, JPEG, PNG, WEBP, PDF.`,
  );
}

const MAX_UPLOAD_BYTES = 10 * 1024 * 1024; // 10MB

@Injectable()
export class UploadsService {
  private readonly logger = new Logger(UploadsService.name);

  constructor(
    private readonly configService: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  async uploadFile(
    file: Express.Multer.File,
    folder = 'general',
  ): Promise<{
    url: string;
    fileName: string;
    originalName: string;
    mimeType: string;
    size: number;
    storage: 'azure_blob' | 'database' | 'local';
  }> {
    if (!file) {
      throw new BadRequestException('File is required');
    }

    const resolvedMimeType = resolveValidatedMimeType(file);

    if (file.size > MAX_UPLOAD_BYTES) {
      throw new BadRequestException('File size exceeds maximum limit of 10MB.');
    }

    const rawExt = path.extname(file.originalname || '').toLowerCase();
    const safeExt =
      EXT_TO_MIME[rawExt] ? rawExt : MIME_TO_EXT[resolvedMimeType] || '.bin';
    const safeFolder = folder.replace(/[^a-zA-Z0-9_-]/g, '');
    const id = uuidv4();
    const fileSlug = `${id}${safeExt}`;
    const blobName = `${safeFolder}/${fileSlug}`;

    const connectionString = this.configService.get<string>(
      'AZURE_BLOB_STORAGE_CONNECTION_STRING',
    );
    const containerName = this.configService.get<string>(
      'AZURE_BLOB_CONTAINER_NAME',
      'vbr-uploads',
    );

    if (connectionString && connectionString.trim().length > 0) {
      try {
        const blobServiceClient = BlobServiceClient.fromConnectionString(connectionString);
        const containerClient = blobServiceClient.getContainerClient(containerName);
        await containerClient.createIfNotExists({ access: 'blob' });

        const blockBlobClient = containerClient.getBlockBlobClient(blobName);
        await blockBlobClient.uploadData(file.buffer, {
          blobHTTPHeaders: { blobContentType: resolvedMimeType },
        });

        return {
          url: blockBlobClient.url,
          fileName: blobName,
          originalName: file.originalname,
          mimeType: resolvedMimeType,
          size: file.size,
          storage: 'azure_blob',
        };
      } catch (error) {
        this.logger.warn(
          `Azure Blob upload failed, falling back to PostgreSQL asset storage: ${
            error instanceof Error ? error.message : String(error)
          }`,
        );
      }
    }

    try {
      const saved = await this.prisma.uploadedAsset.create({
        data: {
          id,
          key: blobName,
          originalName: file.originalname || fileSlug,
          mimeType: resolvedMimeType,
          size: file.size,
          data: file.buffer,
        },
      });

      return {
        url: `/uploads/asset/${saved.id}/${fileSlug}`,
        fileName: blobName,
        originalName: saved.originalName,
        mimeType: saved.mimeType,
        size: saved.size,
        storage: 'database',
      };
    } catch (dbErr) {
      this.logger.warn(
        `Database asset storage failed, falling back to local disk: ${
          dbErr instanceof Error ? dbErr.message : String(dbErr)
        }`,
      );
    }

    const localUploadDir = this.configService.get<string>('LOCAL_UPLOAD_DIR', './uploads');
    const targetPath = path.resolve(localUploadDir, blobName);
    await fs.mkdir(path.dirname(targetPath), { recursive: true });
    await fs.writeFile(targetPath, file.buffer);

    return {
      url: `/uploads/${blobName}`,
      fileName: blobName,
      originalName: file.originalname,
      mimeType: resolvedMimeType,
      size: file.size,
      storage: 'local',
    };
  }

  async getAssetById(id: string) {
    const asset = await this.prisma.uploadedAsset.findUnique({ where: { id } });
    if (!asset) {
      throw new NotFoundException('Uploaded asset not found');
    }
    return asset;
  }
}
