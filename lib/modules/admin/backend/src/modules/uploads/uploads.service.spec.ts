import { BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../../prisma/prisma.service';
import { UploadsService } from './uploads.service';

describe('UploadsService', () => {
  const prisma = {
    uploadedAsset: {
      create: jest.fn().mockImplementation(async ({ data }) => ({
        id: data.id,
        key: data.key,
        originalName: data.originalName,
        mimeType: data.mimeType,
        size: data.size,
        data: data.data,
      })),
    },
  };
  const configService = {
    get: jest.fn((_key: string, defaultValue?: string) => defaultValue),
  };

  const service = new UploadsService(
    configService as unknown as ConfigService,
    prisma as unknown as PrismaService,
  );

  beforeEach(() => {
    jest.clearAllMocks();
  });

  const makeFile = (
    originalname: string,
    mimetype: string,
    buffer: Buffer,
  ): Express.Multer.File =>
    ({
      originalname,
      mimetype,
      size: buffer.length,
      buffer,
    }) as Express.Multer.File;

  it.each([
    [
      'proof.png',
      'application/octet-stream',
      Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00]),
      'image/png',
    ],
    [
      'follow.jpg',
      'application/octet-stream',
      Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00]),
      'image/jpeg',
    ],
    [
      'follow.jpeg',
      'image/pjpeg',
      Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0x00]),
      'image/jpeg',
    ],
    [
      'banner.webp',
      'application/octet-stream',
      Buffer.from('RIFF\x00\x00\x00\x00WEBPVP8 ', 'latin1'),
      'image/webp',
    ],
    [
      'extension-only.PNG',
      'application/octet-stream',
      Buffer.from([1, 2, 3, 4]),
      'image/png',
    ],
  ])(
    'accepts %s (%s) and stores canonical mime %s',
    async (filename, incomingMime, bytes, expectedMime) => {
      const result = await service.uploadFile(
        makeFile(filename, incomingMime, bytes),
        'proof',
      );

      expect(result.mimeType).toBe(expectedMime);
      expect(result.fileName).toMatch(/^proof\//);
      expect(result.storage).toBe('database');
      expect(prisma.uploadedAsset.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({
            mimeType: expectedMime,
          }),
        }),
      );
    },
  );

  it('rejects genuinely unsupported file formats', async () => {
    await expect(
      service.uploadFile(
        makeFile('notes.txt', 'text/plain', Buffer.from('hello world')),
        'proof',
      ),
    ).rejects.toThrow(BadRequestException);
  });
});
