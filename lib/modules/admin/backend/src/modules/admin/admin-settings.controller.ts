import { Body, Controller, Get, Param, Put } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { AdminService } from './admin.service';
import {
  ChangePasswordDto,
  ToggleRoleDto,
  UpdateAdminProfileDto,
  UpdateAppSettingsDto,
} from './dto/admin.dto';

@ApiTags('Admin Settings & Roles')
@ApiBearerAuth('JWT-auth')
@Controller('admin')
export class AdminSettingsController {
  constructor(private readonly adminService: AdminService) {}

  @Get('settings')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'Get admin profile, app settings, and role configurations' })
  getSettings(@CurrentUser() user: AuthenticatedUser) {
    return this.adminService.getSettings(user.id);
  }

  @Put('settings/profile')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'Update authenticated admin profile' })
  updateProfile(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: UpdateAdminProfileDto,
  ) {
    return this.adminService.updateAdminProfile(user.id, dto);
  }

  @Put('settings/password')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'Change authenticated admin password' })
  changePassword(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: ChangePasswordDto,
  ) {
    return this.adminService.changePassword(user.id, dto);
  }

  @Put('settings/app')
  @Roles(UserRole.SUPER_ADMIN)
  @ApiOperation({ summary: 'Update global app settings and maintenance mode' })
  updateAppSettings(
    @Body() dto: UpdateAppSettingsDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.adminService.updateAppSettings(dto, user.name, user.id);
  }

  @Put('roles/:roleId')
  @Roles(UserRole.SUPER_ADMIN)
  @ApiOperation({ summary: 'Enable or disable an admin access role' })
  toggleRole(@Param('roleId') roleId: string, @Body() dto: ToggleRoleDto) {
    return this.adminService.toggleRole(roleId, dto);
  }
}
