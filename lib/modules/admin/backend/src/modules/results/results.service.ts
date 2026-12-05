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

  private isUuid(value?: string | null): value is string {
    return (
      typeof value === 'string' &&
      /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
        value.trim(),
      )
    );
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

    let saved: DrawResult;
    if (this.isUuid(dto.id)) {
      saved = await this.prisma.drawResult.upsert({
        where: { id: dto.id.trim() },
        update: data,
        create: { id: dto.id.trim(), ...data },
      });
    } else {
      const existing = await this.prisma.drawResult.findFirst({
        where: { segment: dto.segment, drawDate: dto.drawDate },
      });
      saved = existing
        ? await this.prisma.drawResult.update({
            where: { id: existing.id },
            data,
          })
        : await this.prisma.drawResult.create({ data });
    }

    if (
      saved.status === PublishStatus.Published &&
      saved.proofUrl &&
      saved.proofUrl.trim().length > 0
    ) {
      const existingProof = await this.prisma.winningProof.findFirst({
        where: { segment: saved.segment },
      });
      const proofData = {
        country: saved.countryType,
        segment: saved.segment,
        date: saved.drawDate,
        market: saved.provider,
        predicted: saved.firstPrize,
        result: saved.prize || `1st: ${saved.firstPrize}`,
        status: 'MATCHED',
        badgeColor: '#00E676',
        proofUrl: saved.proofUrl,
      };
      if (existingProof) {
        await this.prisma.winningProof.update({
          where: { id: existingProof.id },
          data: proofData,
        });
      } else {
        await this.prisma.winningProof.create({ data: proofData });
      }
    }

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
    if (this.isUuid(id)) {
      await this.prisma.drawResult.deleteMany({ where: { id: id.trim() } });
    } else {
      await this.prisma.drawResult.deleteMany({ where: { segment: id } });
    }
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
    const data = {
      country: dto.country,
      segment: dto.segment ?? null,
      date: dto.date,
      market: dto.market,
      predicted: dto.predicted,
      result: dto.result,
      status: dto.status,
      badgeColor: dto.badgeColor ?? '#00E676',
      proofUrl: dto.proofUrl ?? null,
    };

    const existing = dto.segment
      ? await this.prisma.winningProof.findFirst({
          where: { segment: dto.segment },
        })
      : null;

    const created = existing
      ? await this.prisma.winningProof.update({
          where: { id: existing.id },
          data,
        })
      : await this.prisma.winningProof.create({ data });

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
    if (this.isUuid(id)) {
      const existing = await this.prisma.winningProof.findUnique({
        where: { id: id.trim() },
      });
      await this.prisma.winningProof.deleteMany({ where: { id: id.trim() } });
      if (existing?.segment) {
        await this.prisma.drawResult.updateMany({
          where: { segment: existing.segment },
          data: { proofUrl: null, documentName: null },
        });
      }
    } else {
      await this.prisma.winningProof.deleteMany({
        where: { OR: [{ segment: id }, { market: id }] },
      });
      await this.prisma.drawResult.updateMany({
        where: { segment: id },
        data: { proofUrl: null, documentName: null },
      });
    }
    return { deleted: true, id };
  }
}
