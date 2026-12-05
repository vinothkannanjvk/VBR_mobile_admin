import {
  BadRequestException,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { CountryCode, Prisma, PublishStatus, UserRole } from '@prisma/client';
import * as argon2 from 'argon2';
import { buildPaginationMeta } from '../../common/dto/pagination-query.dto';
import { PrismaService } from '../../prisma/prisma.service';
import {
  ChangePasswordDto,
  DashboardUsersQueryDto,
  ToggleRoleDto,
  UpdateAdminProfileDto,
  UpdateAppSettingsDto,
  UpdateUserPreferencesDto,
} from './dto/admin.dto';

@Injectable()
export class AdminService {
  constructor(private readonly prisma: PrismaService) {}

  private formatDisplayDate(date: Date): string {
    return date.toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
    });
  }

  private formatDisplayDateTime(date: Date | null): string {
    if (!date) return 'Never';
    return date.toLocaleString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    });
  }

  private buildDateRange(dateFilter?: string, customDate?: string) {
    const now = new Date();
    const startOfToday = new Date(now.getFullYear(), now.getMonth(), now.getDate());

    if (customDate) {
      const parsed = new Date(customDate);
      if (!Number.isNaN(parsed.getTime())) {
        const start = new Date(parsed.getFullYear(), parsed.getMonth(), parsed.getDate());
        const end = new Date(start.getTime() + 24 * 60 * 60 * 1000);
        return { gte: start, lt: end };
      }
    }

    switch (dateFilter) {
      case 'Today':
        return { gte: startOfToday };
      case 'Yesterday': {
        const startOfYesterday = new Date(startOfToday.getTime() - 24 * 60 * 60 * 1000);
        return { gte: startOfYesterday, lt: startOfToday };
      }
      case 'Last 7 Days': {
        const sevenDaysAgo = new Date(startOfToday.getTime() - 7 * 24 * 60 * 60 * 1000);
        return { gte: sevenDaysAgo };
      }
      default:
        return undefined;
    }
  }

  async getUserActivities(query: DashboardUsersQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const dateRange = this.buildDateRange(query.dateFilter, query.customDate);

    const where: Prisma.UserWhereInput = {
      role: UserRole.USER,
      ...(dateRange ? { lastLoginAt: dateRange } : {}),
      ...(query.search
        ? {
            OR: [
              { displayId: { contains: query.search, mode: 'insensitive' } },
              { name: { contains: query.search, mode: 'insensitive' } },
              { email: { contains: query.search, mode: 'insensitive' } },
              { phone: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [users, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        orderBy: [{ lastLoginAt: 'desc' }, { createdAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
        select: {
          id: true,
          displayId: true,
          name: true,
          email: true,
          phone: true,
          isVip: true,
          createdAt: true,
          lastLoginAt: true,
        },
      }),
      this.prisma.user.count({ where }),
    ]);

    const items = users.map((u) => ({
      id: u.id,
      user_id: u.displayId,
      user_name: u.name,
      email: u.email,
      mobile_number: u.phone,
      is_vip: u.isVip,
      registration_date: this.formatDisplayDate(u.createdAt),
      last_login_date_time: this.formatDisplayDateTime(u.lastLoginAt),
      last_login_timestamp: (u.lastLoginAt ?? u.createdAt).toISOString(),
    }));

    return { items, meta: buildPaginationMeta(total, page, limit) };
  }

  async getDashboard(query: DashboardUsersQueryDto) {
    const now = new Date();
    const startOfToday = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    const oneHourAgo = new Date(now.getTime() - 60 * 60 * 1000);

    const [
      totalRegisteredUsers,
      todayLoggedInUsers,
      newRegistrationsToday,
      recentActiveUsers,
      publishedPredictions,
      vipUpdates,
      resultsAdded,
      userActivitiesResult,
      recentActivityLogs,
      malaysiaPredCount,
      singaporePredCount,
      indiaPredCount,
      malaysiaVipCount,
      singaporeVipCount,
      indiaVipCount,
      malaysiaResCount,
      singaporeResCount,
      indiaResCount,
      settings,
    ] = await Promise.all([
      this.prisma.user.count({ where: { role: UserRole.USER } }),
      this.prisma.user.count({
        where: { role: UserRole.USER, lastLoginAt: { gte: startOfToday } },
      }),
      this.prisma.user.count({
        where: { role: UserRole.USER, createdAt: { gte: startOfToday } },
      }),
      this.prisma.user.count({
        where: { role: UserRole.USER, lastLoginAt: { gte: oneHourAgo } },
      }),
      this.prisma.prediction.count({ where: { status: PublishStatus.Published } }),
      this.prisma.vipNumber.count({ where: { status: PublishStatus.Published } }),
      this.prisma.drawResult.count({ where: { status: PublishStatus.Published } }),
      this.getUserActivities(query),
      this.prisma.adminActivityLog.findMany({
        orderBy: { createdAt: 'desc' },
        take: 10,
      }),
      this.prisma.prediction.count({ where: { country: CountryCode.malaysia } }),
      this.prisma.prediction.count({ where: { country: CountryCode.singapore } }),
      this.prisma.prediction.count({ where: { country: CountryCode.india } }),
      this.prisma.vipNumber.count({ where: { countryType: CountryCode.malaysia } }),
      this.prisma.vipNumber.count({ where: { countryType: CountryCode.singapore } }),
      this.prisma.vipNumber.count({ where: { countryType: CountryCode.india } }),
      this.prisma.drawResult.count({ where: { countryType: CountryCode.malaysia } }),
      this.prisma.drawResult.count({ where: { countryType: CountryCode.singapore } }),
      this.prisma.drawResult.count({ where: { countryType: CountryCode.india } }),
      this.prisma.appSettings.findUnique({ where: { id: 'default' } }),
    ]);

    return {
      total_registered_users: totalRegisteredUsers,
      today_logged_in_users: todayLoggedInUsers,
      new_registrations_today: newRegistrationsToday,
      recent_active_users: recentActiveUsers,
      user_activities: userActivitiesResult.items,
      user_activities_meta: userActivitiesResult.meta,
      total_countries: 3,
      published_predictions: publishedPredictions,
      vip_updates: vipUpdates,
      results_added: resultsAdded,
      mobile_app_connected: !(settings?.maintenanceMode ?? false),
      recent_activities: recentActivityLogs.map((log) => ({
        id: log.id,
        time: log.createdAt.toLocaleTimeString('en-US', {
          hour: '2-digit',
          minute: '2-digit',
        }),
        activity: log.activity,
        country: log.country,
        by: log.byName,
      })),
      country_summaries: [
        {
          country: 'Malaysia',
          predictions_count: malaysiaPredCount,
          vip_count: malaysiaVipCount,
          results_count: malaysiaResCount,
        },
        {
          country: 'Singapore',
          predictions_count: singaporePredCount,
          vip_count: singaporeVipCount,
          results_count: singaporeResCount,
        },
        {
          country: 'India',
          predictions_count: indiaPredCount,
          vip_count: indiaVipCount,
          results_count: indiaResCount,
        },
      ],
    };
  }

  async getSettings(adminId: string) {
    const [admin, settings, roles] = await Promise.all([
      this.prisma.user.findUniqueOrThrow({ where: { id: adminId } }),
      this.prisma.appSettings.upsert({
        where: { id: 'default' },
        update: {},
        create: { id: 'default' },
      }),
      this.prisma.adminRoleConfig.findMany({ orderBy: { roleName: 'asc' } }),
    ]);

    return {
      admin_name: admin.name,
      admin_email: admin.email,
      support_email: settings.supportEmail,
      maintenance_mode: settings.maintenanceMode,
      app_version: settings.appVersion,
      roles: roles.map((r) => ({
        id: r.id,
        role_key: r.roleKey,
        role_name: r.roleName,
        description: r.description,
        is_active: r.isActive,
      })),
    };
  }

  async updateAdminProfile(adminId: string, dto: UpdateAdminProfileDto) {
    const updated = await this.prisma.user.update({
      where: { id: adminId },
      data: {
        name: dto.name.trim(),
        email: dto.email.trim().toLowerCase(),
      },
      select: {
        id: true,
        name: true,
        email: true,
        role: true,
      },
    });
    return updated;
  }

  async changePassword(adminId: string, dto: ChangePasswordDto) {
    const admin = await this.prisma.user.findUniqueOrThrow({ where: { id: adminId } });
    const matches = await argon2.verify(admin.passwordHash, dto.currentPassword);
    if (!matches) {
      throw new UnauthorizedException('Current password is incorrect.');
    }
    if (dto.currentPassword === dto.newPassword) {
      throw new BadRequestException('New password must differ from current password.');
    }

    const passwordHash = await argon2.hash(dto.newPassword);
    await this.prisma.user.update({
      where: { id: adminId },
      data: { passwordHash },
    });

    return { message: 'Password updated successfully' };
  }

  async updateAppSettings(dto: UpdateAppSettingsDto, adminName = 'Admin', adminId?: string) {
    const updated = await this.prisma.appSettings.upsert({
      where: { id: 'default' },
      update: {
        supportEmail: dto.supportEmail.trim(),
        maintenanceMode: dto.maintenanceMode,
      },
      create: {
        id: 'default',
        supportEmail: dto.supportEmail.trim(),
        maintenanceMode: dto.maintenanceMode,
      },
    });

    await this.prisma.adminActivityLog.create({
      data: {
        activity: `Updated app settings (maintenanceMode=${updated.maintenanceMode})`,
        country: 'All Countries',
        byName: adminName,
        byUserId: adminId || null,
      },
    });

    return {
      support_email: updated.supportEmail,
      maintenance_mode: updated.maintenanceMode,
      app_version: updated.appVersion,
    };
  }

  async toggleRole(roleId: string, dto: ToggleRoleDto) {
    const existing = await this.prisma.adminRoleConfig.findUnique({ where: { id: roleId } });
    if (!existing) {
      throw new NotFoundException(`Role "${roleId}" not found`);
    }
    if (existing.roleKey === UserRole.SUPER_ADMIN && !dto.isActive) {
      throw new BadRequestException('Super Admin role cannot be disabled.');
    }

    const updated = await this.prisma.adminRoleConfig.update({
      where: { id: roleId },
      data: {
        isActive: dto.isActive,
        ...(dto.description !== undefined ? { description: dto.description } : {}),
      },
    });

    return {
      id: updated.id,
      role_key: updated.roleKey,
      role_name: updated.roleName,
      description: updated.description,
      is_active: updated.isActive,
    };
  }

  async getPublicAppConfig() {
    const settings = await this.prisma.appSettings.upsert({
      where: { id: 'default' },
      update: {},
      create: { id: 'default' },
    });
    const now = new Date();
    const dd = String(now.getDate()).padStart(2, '0');
    const mm = String(now.getMonth() + 1).padStart(2, '0');
    const yy = String(now.getFullYear()).slice(-2);
    const liveSlashDate = `${dd} / ${mm} / ${yy}`;
    const currentDateStr =
      !settings.currentDateStr || settings.currentDateStr === '16 / 11 / 26'
        ? liveSlashDate
        : settings.currentDateStr;
    return {
      supportEmail: settings.supportEmail,
      maintenanceMode: settings.maintenanceMode,
      appVersion: settings.appVersion,
      currentDateStr,
    };
  }

  async updateUserPreferences(userId: string, dto: UpdateUserPreferencesDto) {
    const updated = await this.prisma.user.update({
      where: { id: userId },
      data: {
        ...(dto.selectedCountry !== undefined ? { selectedCountry: dto.selectedCountry } : {}),
        ...(dto.selectedSegment !== undefined ? { selectedSegment: dto.selectedSegment } : {}),
        ...(dto.notificationsEnabled !== undefined
          ? { notificationsEnabled: dto.notificationsEnabled }
          : {}),
        ...(dto.language !== undefined ? { language: dto.language } : {}),
      },
      select: {
        id: true,
        selectedCountry: true,
        selectedSegment: true,
        notificationsEnabled: true,
        language: true,
      },
    });
    return updated;
  }
}
