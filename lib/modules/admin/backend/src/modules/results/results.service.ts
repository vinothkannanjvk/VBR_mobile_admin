import { Injectable } from '@nestjs/common';
import { CountryCode, DrawResult, Prisma, PublishStatus } from '@prisma/client';
import { buildPaginationMeta } from '../../common/dto/pagination-query.dto';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateProofDto, ResultsQueryDto, SaveResultDto } from './dto/results.dto';

@Injectable()
export class ResultsService {
  constructor(private readonly prisma: PrismaService) {}

  private normalizeCountry(input?: string): CountryCode | undefined {
    if (!input || input.toLowerCase() === 'all') return undefined;
    const lower = input.toLowerCase().trim();
    if (lower.includes('malaysia')) return CountryCode.malaysia;
    if (lower.includes('singapore')) return CountryCode.singapore;
    if (lower.includes('india') || lower.includes('kerala')) return CountryCode.india;
    return undefined;
  }

  private serializeResult(item: DrawResult) {
    return {
      ...item,
      draw_date: item.drawDate,
      first_prize: item.firstPrize,
      second_prize: item.secondPrize,
      third_prize: item.thirdPrize,
      proof_url: item.proofUrl,
      document_name: item.documentName,
    };
  }

  async findResults(query: ResultsQueryDto, publishedOnly = false) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const countryType = this.normalizeCountry(query.country);

    const where: Prisma.DrawResultWhereInput = {
      ...(publishedOnly
        ? { status: PublishStatus.Published }
        : query.status
          ? { status: query.status }
          : {}),
      ...(countryType ? { countryType } : {}),
      ...(query.segment && query.segment !== 'all' ? { segment: query.segment } : {}),
      ...(query.type && query.type !== 'All' ? { type: query.type } : {}),
      ...(query.tab === 'latest' ? { isLatest: true } : {}),
      ...(query.search
        ? {
            OR: [
              { title: { contains: query.search, mode: 'insensitive' } },
              { provider: { contains: query.search, mode: 'insensitive' } },
              { firstPrize: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [rows, total] = await Promise.all([
      this.prisma.drawResult.findMany({
        where,
        orderBy: { updatedAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.drawResult.count({ where }),
    ]);

    return {
      items: rows.map((row) => this.serializeResult(row)),
      meta: buildPaginationMeta(total, page, limit),
    };
  }

  async saveResult(dto: SaveResultDto, adminName = 'Admin', adminId?: string) {
    const type = dto.type ?? '4D';
    const data = {
      country: dto.country,
      countryType: dto.countryType,
      provider: dto.provider,
      segment: dto.segment,
      type,
      drawDate: dto.drawDate,
      firstPrize: dto.firstPrize,
      secondPrize: dto.secondPrize,
      thirdPrize: dto.thirdPrize,
      title: dto.title || `${dto.country} ${type}`,
      prize: dto.prize || `1st: ${dto.firstPrize}`,
      filterCategory: dto.filterCategory || dto.country,
      proofUrl: dto.proofUrl ?? null,
      documentName: dto.documentName ?? null,
      caption: dto.caption ?? '',
      isLatest: dto.isLatest ?? true,
      status: dto.status ?? PublishStatus.Published,
    };

    const saved = dto.id
      ? await this.prisma.drawResult.upsert({
          where: { id: dto.id },
          update: data,
          create: { id: dto.id, ...data },
        })
      : await this.prisma.drawResult.create({ data });

    await this.prisma.adminActivityLog.create({
      data: {
        activity:
          saved.status === PublishStatus.Published
            ? `Published draw results & proof (${saved.provider})`
            : `Saved draw result draft (${saved.provider})`,
        country: saved.country,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return this.serializeResult(saved);
  }

  async deleteResult(id: string) {
    await this.prisma.drawResult.delete({ where: { id } });
    return { deleted: true, id };
  }

  async findProofs(query: ResultsQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const country = this.normalizeCountry(query.country);

    const where: Prisma.WinningProofWhereInput = {
      ...(country ? { country } : {}),
      ...(query.segment && query.segment !== 'all' ? { segment: query.segment } : {}),
      ...(query.search
        ? {
            OR: [
              { market: { contains: query.search, mode: 'insensitive' } },
              { predicted: { contains: query.search, mode: 'insensitive' } },
              { status: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.winningProof.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.winningProof.count({ where }),
    ]);

    return { items, meta: buildPaginationMeta(total, page, limit) };
  }

  async createProof(dto: CreateProofDto, adminName = 'Admin', adminId?: string) {
    const created = await this.prisma.winningProof.create({
      data: {
        country: dto.country,
        segment: dto.segment ?? null,
        date: dto.date,
        market: dto.market,
        predicted: dto.predicted,
        result: dto.result,
        status: dto.status,
        badgeColor: dto.badgeColor ?? '#00E676',
        proofUrl: dto.proofUrl ?? null,
      },
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity: `Added winning proof (${created.market})`,
        country: created.country,
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return created;
  }

  async deleteProof(id: string) {
    await this.prisma.winningProof.delete({ where: { id } });
    return { deleted: true, id };
  }
}
