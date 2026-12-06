import { Injectable } from '@nestjs/common';
import { CountryCode } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import {
  CreateFollowNumberDto,
  MonthlyFollowQueryDto,
  SaveFollowImageDto,
} from './dto/monthly-follow.dto';

@Injectable()
export class MonthlyFollowService {
  constructor(private readonly prisma: PrismaService) {}

  private normalizeCountry(input?: string): CountryCode | undefined {
    if (!input) return undefined;
    const lower = input.toLowerCase().trim();
    if (lower.includes('malaysia')) return CountryCode.malaysia;
    if (lower.includes('singapore')) return CountryCode.singapore;
    if (lower.includes('india') || lower.includes('kerala')) return CountryCode.india;
    return undefined;
  }

  private getCurrentMonthYear(): string {
    return new Date().toLocaleString('en-US', {
      month: 'long',
      year: 'numeric',
    });
  }

  async getMonthlyFollow(query: MonthlyFollowQueryDto) {
    const country = this.normalizeCountry(query.country);
    const whereImages = {
      isActive: true,
      ...(country ? { countryType: country } : {}),
      ...(query.segment && query.segment !== 'all' ? { segment: query.segment } : {}),
    };

    const whereNumbers = {
      ...(country ? { country } : {}),
      ...(query.segment && query.segment !== 'all' ? { segment: query.segment } : {}),
      ...(query.month ? { month: query.month } : {}),
    };

    const [rawImages, numbers] = await Promise.all([
      this.prisma.monthlyFollowImage.findMany({
        where: whereImages,
        orderBy: { updatedAt: 'desc' },
      }),
      this.prisma.monthlyFollowNumber.findMany({
        where: whereNumbers,
        orderBy: [{ sortOrder: 'asc' }, { createdAt: 'asc' }],
      }),
    ]);

    const images = rawImages.map((img) => {
      const urls = (img.imageUrls && img.imageUrls.length > 0)
        ? img.imageUrls.filter((u) => u && u.trim().length > 0)
        : (img.imageUrl && img.imageUrl.trim().length > 0 ? [img.imageUrl.trim()] : []);
      const docs = (img.documentNames && img.documentNames.length > 0)
        ? img.documentNames
        : (img.documentName && img.documentName.trim().length > 0 ? [img.documentName] : []);
      return {
        ...img,
        imageUrl: urls[0] ?? img.imageUrl ?? '',
        imageUrls: urls,
        documentName: docs[0] ?? img.documentName ?? '',
        documentNames: docs,
      };
    });

    const defaultMonth = this.getCurrentMonthYear();
    return {
      month: query.month || numbers[0]?.month || images[0]?.month || defaultMonth,
      image: images[0] || null,
      images,
      numbers: numbers.map((n) => ({
        id: n.id,
        date: n.dateLabel,
        number: n.number,
        month: n.month,
        country: n.country,
        segment: n.segment,
      })),
    };
  }

  async saveFollowImage(dto: SaveFollowImageDto, adminName = 'Admin', adminId?: string) {
    const defaultMonth = this.getCurrentMonthYear();
    const rawUrls = (dto.imageUrls && dto.imageUrls.length > 0)
      ? dto.imageUrls
      : (dto.imageUrl ? [dto.imageUrl] : []);
    const urls = rawUrls.map((u) => u.trim()).filter((u) => u.length > 0);
    const rawDocs = (dto.documentNames && dto.documentNames.length > 0)
      ? dto.documentNames
      : (dto.documentName ? [dto.documentName] : []);
    const docs = urls.map((_, idx) => {
      const candidate = rawDocs[idx]?.toString().trim();
      return candidate && candidate.length > 0
        ? candidate
        : (dto.documentName?.trim() || `Follow_Number_${idx + 1}.jpg`);
    });

    if (urls.length === 0) {
      await this.prisma.monthlyFollowImage.deleteMany({
        where: {
          OR: [{ keyName: dto.keyName }, { segment: dto.segment }],
        },
      });
      return {
        keyName: dto.keyName,
        countryType: dto.countryType,
        segment: dto.segment,
        title: dto.title,
        imageUrl: '',
        imageUrls: [],
        documentName: '',
        documentNames: [],
        month: dto.month ?? defaultMonth,
        isActive: false,
      };
    }

    const saved = await this.prisma.monthlyFollowImage.upsert({
      where: { keyName: dto.keyName },
      update: {
        countryType: dto.countryType,
        segment: dto.segment,
        title: dto.title,
        imageUrl: urls[0],
        imageUrls: urls,
        documentName: docs[0] ?? 'Follow_Number.jpg',
        documentNames: docs,
        month: dto.month ?? defaultMonth,
        isActive: dto.isActive ?? true,
      },
      create: {
        keyName: dto.keyName,
        countryType: dto.countryType,
        segment: dto.segment,
        title: dto.title,
        imageUrl: urls[0],
        imageUrls: urls,
        documentName: docs[0] ?? 'Follow_Number.jpg',
        documentNames: docs,
        month: dto.month ?? defaultMonth,
        isActive: dto.isActive ?? true,
      },
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity: `Saved Weekly/Monthly Follow images (${saved.keyName}, ${urls.length})`,
        country: saved.countryType,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return saved;
  }

  async deleteFollowImage(keyName: string) {
    await this.prisma.monthlyFollowImage.deleteMany({
      where: {
        OR: [{ keyName }, { segment: keyName }],
      },
    });
    return { deleted: true, keyName };
  }

  async addFollowNumber(dto: CreateFollowNumberDto) {
    return this.prisma.monthlyFollowNumber.create({
      data: {
        country: dto.country,
        segment: dto.segment,
        month: dto.month,
        dateLabel: dto.dateLabel,
        number: dto.number,
        sortOrder: dto.sortOrder ?? 0,
      },
    });
  }

  async deleteFollowNumber(id: string) {
    await this.prisma.monthlyFollowNumber.delete({ where: { id } });
    return { deleted: true, id };
  }
}
