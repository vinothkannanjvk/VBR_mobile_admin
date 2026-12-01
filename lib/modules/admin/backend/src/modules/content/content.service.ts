import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { AppContent, ContentType } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { SaveContentDto } from './dto/content.dto';

@Injectable()
export class ContentService {
  constructor(private readonly prisma: PrismaService) {}

  private serializeContent(item: AppContent) {
    return {
      ...item,
      content_type: item.contentType,
      logo_url: item.logoUrl,
      updated_at: item.updatedAt.toISOString(),
    };
  }

  private parseContentType(raw: string): ContentType {
    const normalized = raw.trim().toLowerCase();
    if (
      normalized === ContentType.welcome ||
      normalized === ContentType.about_us ||
      normalized === ContentType.terms ||
      normalized === ContentType.privacy
    ) {
      return normalized;
    }
    throw new BadRequestException(
      `Invalid contentType "${raw}". Expected one of: welcome, about_us, terms, privacy`,
    );
  }

  async findAll() {
    const items = await this.prisma.appContent.findMany({
      orderBy: { contentType: 'asc' },
    });
    return items.map((item) => this.serializeContent(item));
  }

  async findByType(rawType: string) {
    const contentType = this.parseContentType(rawType);
    const item = await this.prisma.appContent.findUnique({
      where: { contentType },
    });
    if (!item) {
      throw new NotFoundException(`Content "${contentType}" not found`);
    }
    return this.serializeContent(item);
  }

  async save(dto: SaveContentDto, adminName = 'Admin', adminId?: string) {
    const saved = await this.prisma.appContent.upsert({
      where: { contentType: dto.contentType },
      update: {
        title: dto.title.trim(),
        content: dto.content.trim(),
        ...(dto.logoUrl !== undefined ? { logoUrl: dto.logoUrl } : {}),
      },
      create: {
        contentType: dto.contentType,
        title: dto.title.trim(),
        content: dto.content.trim(),
        logoUrl: dto.logoUrl ?? null,
      },
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity: `Updated app content (${saved.title})`,
        country: 'All Countries',
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return this.serializeContent(saved);
  }
}
