import {
  Controller,
  Get,
  Param,
  Post,
  Query,
  Req,
  Res,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import {
  ApiBearerAuth,
  ApiBody,
  ApiConsumes,
  ApiOperation,
  ApiQuery,
  ApiTags,
} from '@nestjs/swagger';
import { Response } from 'express';
import { memoryStorage } from 'multer';
import { Public } from '../../common/decorators/public.decorator';
import { CONTENT_EDITOR_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { UploadsService } from './uploads.service';

@ApiTags('Admin Uploads')
@ApiBearerAuth('JWT-auth')
@Roles(...CONTENT_EDITOR_ROLES)
@Controller('admin/uploads')
export class UploadsController {
  constructor(private readonly uploadsService: UploadsService) {}

  @Post()
  @ApiOperation({
    summary: 'Upload proof document, monthly follow image, or app content banner',
  })
  @ApiConsumes('multipart/form-data')
  @ApiQuery({ name: 'folder', required: false, example: 'proofs' })
  @ApiBody({
    schema: {
      type: 'object',
      properties: {
        file: { type: 'string', format: 'binary' },
      },
      required: ['file'],
    },
  })
  @UseInterceptors(
    FileInterceptor('file', {
      storage: memoryStorage(),
      limits: { fileSize: 10 * 1024 * 1024 },
    }),
  )
  upload(
    @UploadedFile() file: Express.Multer.File,
    @Query('folder') folder?: string,
    @Req() req?: { body?: { folder?: string } },
  ) {
    const resolvedFolder = folder || req?.body?.folder || 'general';
    return this.uploadsService.uploadFile(file, resolvedFolder);
  }
}

@ApiTags('Public Uploaded Assets')
@Public()
@Controller('uploads')
export class PublicUploadsController {
  constructor(private readonly uploadsService: UploadsService) {}

  @Get('asset/:id')
  @ApiOperation({ summary: 'Serve uploaded asset from persistent PostgreSQL storage' })
  async serveAsset(@Param('id') id: string, @Res() res: Response) {
    const asset = await this.uploadsService.getAssetById(id);
    res.setHeader('Content-Type', asset.mimeType);
    res.setHeader('Content-Length', asset.size.toString());
    res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
    res.send(asset.data);
  }

  @Get('asset/:id/:filename')
  @ApiOperation({ summary: 'Serve uploaded asset with filename from persistent PostgreSQL storage' })
  async serveAssetWithFilename(@Param('id') id: string, @Res() res: Response) {
    return this.serveAsset(id, res);
  }
}
