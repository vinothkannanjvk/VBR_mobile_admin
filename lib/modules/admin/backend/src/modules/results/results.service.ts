import { Injectable } from '@nestjs/common';
import { CountryCode, DrawResult, Prisma, PublishStatus, WinningProof } from '@prisma/client';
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

  private resolveUrls(urls?: string[] | null, singleUrl?: string | null): string[] {
    if (urls && urls.length > 0) {
      return urls.map((u) => u.trim()).filter((u) => u.length > 0);
    }
    if (singleUrl && singleUrl.trim().length > 0) {
      return [singleUrl.trim()];
    }
    return [];
  }

  private resolveDocNames(
    names?: string[] | null,
    singleName?: string | null,
    count = 0,
  ): string[] {
    if (names && names.length > 0) {
      return names.map((n) => n.trim()).filter((n) => n.length > 0);
    }
    if (singleName && singleName.trim().length > 0) {
      return [singleName.trim()];
    }
    if (count > 0) {
      return Array.from({ length: count }, (_, idx) => `Proof_${idx + 1}.png`);
    }
    return [];
  }

  private serializeResult(item: DrawResult) {
    const proofUrls = this.resolveUrls(item.proofUrls, item.proofUrl);
    const documentNames = this.resolveDocNames(
      item.documentNames,
      item.documentName,
      proofUrls.length,
    );
    const firstProof = proofUrls[0] ?? item.proofUrl ?? null;
    const firstDoc = documentNames[0] ?? item.documentName ?? null;
    return {
      ...item,
      proofUrl: firstProof,
      proofUrls,
      documentName: firstDoc,
      documentNames,
      draw_date: item.drawDate,
      first_prize: item.firstPrize,
      second_prize: item.secondPrize,
      third_prize: item.thirdPrize,
      proof_url: firstProof,
      proof_urls: proofUrls,
      document_name: firstDoc,
      document_names: documentNames,
    };
  }

  private serializeProof(item: WinningProof) {
    const proofUrls = this.resolveUrls(item.proofUrls, item.proofUrl);
    const documentNames = this.resolveDocNames(
      item.documentNames,
      item.documentName,
      proofUrls.length,
    );
    const firstProof = proofUrls[0] ?? item.proofUrl ?? null;
    const firstDoc = documentNames[0] ?? item.documentName ?? null;
    return {
      ...item,
      proofUrl: firstProof,
      proofUrls,
      documentName: firstDoc,
      documentNames,
      proof_url: firstProof,
      proof_urls: proofUrls,
      document_name: firstDoc,
      document_names: documentNames,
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
    const hasExplicitProofs = dto.proofUrls !== undefined || dto.proofUrl !== undefined;
    const resolvedUrls = this.resolveUrls(dto.proofUrls, dto.proofUrl);
    const resolvedDocs = this.resolveDocNames(
      dto.documentNames,
      dto.documentName,
      resolvedUrls.length,
    );

    const data: {
      country: string;
      countryType: CountryCode;
      provider: string;
      segment: string;
      type: string;
      drawDate: string;
      firstPrize: string;
      secondPrize: string;
      thirdPrize: string;
      title: string;
      prize: string;
      filterCategory: string;
      proofUrl?: string | null;
      proofUrls?: string[];
      documentName?: string | null;
      documentNames?: string[];
      caption: string;
      isLatest: boolean;
      status: PublishStatus;
    } = {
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
      caption: dto.caption ?? '',
      isLatest: dto.isLatest ?? true,
      status: dto.status ?? PublishStatus.Published,
    };

    if (hasExplicitProofs) {
      data.proofUrl = resolvedUrls[0] ?? null;
      data.proofUrls = resolvedUrls;
      data.documentName = resolvedDocs[0] ?? null;
      data.documentNames = resolvedDocs;
    }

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

    const savedUrls = this.resolveUrls(saved.proofUrls, saved.proofUrl);
    const savedDocs = this.resolveDocNames(
      saved.documentNames,
      saved.documentName,
      savedUrls.length,
    );

    if (saved.status === PublishStatus.Published && savedUrls.length > 0) {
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
        proofUrl: savedUrls[0],
        proofUrls: savedUrls,
        documentName: savedDocs[0] ?? null,
        documentNames: savedDocs,
      };
      if (existingProof) {
        await this.prisma.winningProof.update({
          where: { id: existingProof.id },
          data: proofData,
        });
      } else {
        await this.prisma.winningProof.create({ data: proofData });
      }
    } else if (hasExplicitProofs && savedUrls.length === 0) {
      await this.prisma.winningProof.deleteMany({
        where: { segment: saved.segment },
      });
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

    const [rows, total] = await Promise.all([
      this.prisma.winningProof.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.winningProof.count({ where }),
    ]);

    return {
      items: rows.map((row) => this.serializeProof(row)),
      meta: buildPaginationMeta(total, page, limit),
    };
  }

  async createProof(dto: CreateProofDto, adminName = 'Admin', adminId?: string) {
    const resolvedUrls = this.resolveUrls(dto.proofUrls, dto.proofUrl);
    const resolvedDocs = this.resolveDocNames(
      dto.documentNames,
      dto.documentName,
      resolvedUrls.length,
    );
    const data = {
      country: dto.country,
      segment: dto.segment ?? null,
      date: dto.date,
      market: dto.market,
      predicted: dto.predicted,
      result: dto.result,
      status: dto.status,
      badgeColor: dto.badgeColor ?? '#00E676',
      proofUrl: resolvedUrls[0] ?? null,
      proofUrls: resolvedUrls,
      documentName: resolvedDocs[0] ?? null,
      documentNames: resolvedDocs,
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

    return this.serializeProof(created);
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
          data: {
            proofUrl: null,
            proofUrls: [],
            documentName: null,
            documentNames: [],
          },
        });
      }
    } else {
      await this.prisma.winningProof.deleteMany({
        where: { OR: [{ segment: id }, { market: id }] },
      });
      await this.prisma.drawResult.updateMany({
        where: { segment: id },
        data: {
          proofUrl: null,
          proofUrls: [],
          documentName: null,
          documentNames: [],
        },
      });
    }
    return { deleted: true, id };
  }
}
