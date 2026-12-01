import { Injectable, NotFoundException } from '@nestjs/common';
import { Prisma, PublishStatus } from '@prisma/client';
import { buildPaginationMeta } from '../../common/dto/pagination-query.dto';
import { PrismaService } from '../../prisma/prisma.service';
import { PredictionQueryDto, UpsertPredictionDto } from './dto/prediction.dto';

@Injectable()
export class PredictionsService {
  constructor(private readonly prisma: PrismaService) {}

  async findPublished(query: PredictionQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const where: Prisma.PredictionWhereInput = {
      status: PublishStatus.Published,
      ...(query.country ? { country: query.country } : {}),
      ...(query.segment ? { segment: query.segment } : {}),
      ...(query.search
        ? {
            OR: [
              { segment: { contains: query.search, mode: 'insensitive' } },
              { countryName: { contains: query.search, mode: 'insensitive' } },
              { todayFocus: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.prediction.findMany({
        where,
        orderBy: { updatedAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.prediction.count({ where }),
    ]);

    return { items, meta: buildPaginationMeta(total, page, limit) };
  }

  async findBySegment(segment: string, publishedOnly = true) {
    const prediction = await this.prisma.prediction.findUnique({
      where: { segment },
    });
    if (!prediction || (publishedOnly && prediction.status !== PublishStatus.Published)) {
      throw new NotFoundException(`Prediction for segment "${segment}" not found`);
    }
    return prediction;
  }

  async findAllAdmin(query: PredictionQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const where: Prisma.PredictionWhereInput = {
      ...(query.country ? { country: query.country } : {}),
      ...(query.segment ? { segment: query.segment } : {}),
      ...(query.status ? { status: query.status } : {}),
      ...(query.search
        ? {
            OR: [
              { segment: { contains: query.search, mode: 'insensitive' } },
              { countryName: { contains: query.search, mode: 'insensitive' } },
              { todayFocus: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.prediction.findMany({
        where,
        orderBy: { updatedAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.prediction.count({ where }),
    ]);

    return { items, meta: buildPaginationMeta(total, page, limit) };
  }

  async upsert(dto: UpsertPredictionDto, adminName = 'Admin', adminId?: string) {
    const data = {
      segment: dto.segment,
      country: dto.country,
      countryName: dto.countryName,
      date: dto.date,
      baseNumbers: dto.baseNumbers ?? [],
      numbers3D: dto.numbers3D ?? dto.abcNumbers ?? [],
      extra3D: dto.extra3D ?? null,
      todayFocus: dto.todayFocus,
      focusLabel: dto.focusLabel ?? null,
      abcNumbers: dto.abcNumbers ?? [],
      numbers4D: dto.numbers4D ?? [],
      status: dto.status ?? PublishStatus.Published,
    };

    const saved = await this.prisma.prediction.upsert({
      where: { segment: dto.segment },
      update: data,
      create: data,
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity:
          saved.status === PublishStatus.Published
            ? `Published prediction numbers (${saved.segment})`
            : `Saved prediction draft (${saved.segment})`,
        country: saved.countryName,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return saved;
  }

  async deleteBySegment(segment: string) {
    await this.prisma.prediction.delete({ where: { segment } });
    return { deleted: true, segment };
  }
}
