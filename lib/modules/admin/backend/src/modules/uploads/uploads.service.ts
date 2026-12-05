import { BlobServiceClient } from '@azure/storage-blob';
import { BadRequestException, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as fs from 'fs/promises';
import * as path from 'path';
import { v4 as uuidv4 } from 'uuid';

const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
  'application/pdf',
]);

const MAX_UPLOAD_BYTES = 10 * 1024 * 1024; // 10MB

@Injectable()
export class UploadsService {
  private readonly logger = new Logger(UploadsService.name);

  constructor(private readonly configService: ConfigService) {}

  async uploadFile(
    file: Express.Multer.File,
    folder = 'general',
  ): Promise<{
    url: string;
    fileName: string;
    originalName: string;
    mimeType: string;
    size: number;
    storage: 'azure_blob' | 'local';
  }> {
    if (!file) {
      throw new BadRequestException('File is required');
    }

    if (!ALLOWED_MIME_TYPES.has(file.mimetype)) {
      throw new BadRequestException(
        `Unsupported file type "${file.mimetype}". Allowed: JPG, PNG, WebP, PDF.`,
      );
    }

    if (file.size > MAX_UPLOAD_BYTES) {
      throw new BadRequestException('File size exceeds maximum limit of 10MB.');
    }

    const safeExt = path.extname(file.originalname || '').toLowerCase() || '.bin';
    const safeFolder = folder.replace(/[^a-zA-Z0-9_-]/g, '');
    const blobName = `${safeFolder}/${uuidv4()}${safeExt}`;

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
          blobHTTPHeaders: { blobContentType: file.mimetype },
        });

        return {
          url: blockBlobClient.url,
          fileName: blobName,
          originalName: file.originalname,
          mimeType: file.mimetype,
          size: file.size,
          storage: 'azure_blob',
        };
      } catch (error) {
        this.logger.warn(
          `Azure Blob upload failed, falling back to local storage: ${
            error instanceof Error ? error.message : String(error)
          }`,
        );
      }
    }

    const localUploadDir = this.configService.get<string>('LOCAL_UPLOAD_DIR', './uploads');
    const targetPath = path.resolve(localUploadDir, blobName);
    await fs.mkdir(path.dirname(targetPath), { recursive: true });
    await fs.writeFile(targetPath, file.buffer);

    return {
      url: `/uploads/${blobName}`,
      fileName: blobName,
      originalName: file.originalname,
      mimeType: file.mimetype,
      size: file.size,
      storage: 'local',
    };
  }
}
