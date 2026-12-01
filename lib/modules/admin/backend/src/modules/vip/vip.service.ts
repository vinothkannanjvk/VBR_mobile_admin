import { Injectable, NotFoundException } from '@nestjs/common';
import { CountryCode, Prisma, PublishStatus, VipNumber } from '@prisma/client';
import { buildPaginationMeta } from '../../common/dto/pagination-query.dto';
import { PrismaService } from '../../prisma/prisma.service';
import { UpsertVipDto, VipQueryDto } from './dto/vip.dto';

@Injectable()
export class VipService {
  constructor(private readonly prisma: PrismaService) {}

  private normalizeCountry(input?: string): CountryCode | undefined {
    if (!input) return undefined;
    const lower = input.toLowerCase().trim();
    if (lower.includes('malaysia')) return CountryCode.malaysia;
    if (lower.includes('singapore')) return CountryCode.singapore;
    if (lower.includes('india') || lower.includes('kerala')) return CountryCode.india;
    return undefined;
  }

  private serializeVip(item: VipNumber) {
    return {
      ...item,
      country_type: item.countryType,
      today_focus: item.todayFocus,
      all_board: item.allBoard,
      ab_ac_bc: item.abAcBc,
    };
  }

  async findAll(query: VipQueryDto, publishedOnly = false) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const countryType = this.normalizeCountry(query.country);

    const where: Prisma.VipNumberWhereInput = {
      ...(publishedOnly
        ? { status: PublishStatus.Published }
        : query.status
          ? { status: query.status }
          : {}),
      ...(countryType ? { countryType } : {}),
      ...(query.segment && query.segment !== 'all' ? { segment: query.segment } : {}),
      ...(query.type && query.type !== 'All' ? { type: query.type } : {}),
      ...(query.search
        ? {
            OR: [
              { provider: { contains: query.search, mode: 'insensitive' } },
              { segment: { contains: query.search, mode: 'insensitive' } },
              { todayFocus: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [rows, total] = await Promise.all([
      this.prisma.vipNumber.findMany({
        where,
        orderBy: { updatedAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.vipNumber.count({ where }),
    ]);

    return {
      items: rows.map((row) => this.serializeVip(row)),
      meta: buildPaginationMeta(total, page, limit),
    };
  }

  async findBySegment(segment: string, publishedOnly = true) {
    const item = await this.prisma.vipNumber.findFirst({
      where: {
        segment,
        ...(publishedOnly ? { status: PublishStatus.Published } : {}),
      },
      orderBy: { updatedAt: 'desc' },
    });
    if (!item) {
      throw new NotFoundException(`VIP numbers for segment "${segment}" not found`);
    }
    return this.serializeVip(item);
  }

  async upsert(dto: UpsertVipDto, adminName = 'Admin', adminId?: string) {
    const type = dto.type ?? 'Focus';
    const data = {
      country: dto.country,
      countryType: dto.countryType,
      provider: dto.provider,
      segment: dto.segment,
      date: dto.date,
      numbers: dto.numbers ?? [],
      numbers3D: dto.numbers3D ?? [],
      status: dto.status ?? PublishStatus.Published,
      type,
      todayFocus: dto.todayFocus ?? dto.d4 ?? null,
      allBoard: dto.allBoard ?? null,
      abc: dto.abc ?? null,
      abAcBc: dto.abAcBc ?? null,
      d4: dto.d4 ?? null,
    };

    const saved = await this.prisma.vipNumber.upsert({
      where: {
        segment_type: {
          segment: dto.segment,
          type,
        },
      },
      update: data,
      create: data,
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity:
          saved.status === PublishStatus.Published
            ? `Updated VIP numbers (${saved.segment})`
            : `Saved VIP draft (${saved.segment})`,
        country: saved.country,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return this.serializeVip(saved);
  }

  async updateById(id: string, dto: Partial<UpsertVipDto>, adminName = 'Admin', adminId?: string) {
    const updated = await this.prisma.vipNumber.update({
      where: { id },
      data: {
        ...(dto.country !== undefined ? { country: dto.country } : {}),
        ...(dto.countryType !== undefined ? { countryType: dto.countryType } : {}),
        ...(dto.provider !== undefined ? { provider: dto.provider } : {}),
        ...(dto.date !== undefined ? { date: dto.date } : {}),
        ...(dto.numbers !== undefined ? { numbers: dto.numbers } : {}),
        ...(dto.numbers3D !== undefined ? { numbers3D: dto.numbers3D } : {}),
        ...(dto.status !== undefined ? { status: dto.status } : {}),
        ...(dto.todayFocus !== undefined ? { todayFocus: dto.todayFocus } : {}),
        ...(dto.allBoard !== undefined ? { allBoard: dto.allBoard } : {}),
        ...(dto.abc !== undefined ? { abc: dto.abc } : {}),
        ...(dto.abAcBc !== undefined ? { abAcBc: dto.abAcBc } : {}),
        ...(dto.d4 !== undefined ? { d4: dto.d4 } : {}),
      },
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity: `Updated VIP numbers (${updated.segment})`,
        country: updated.country,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return this.serializeVip(updated);
  }

  async remove(id: string) {
    await this.prisma.vipNumber.delete({ where: { id } });
    return { deleted: true, id };
  }
}
