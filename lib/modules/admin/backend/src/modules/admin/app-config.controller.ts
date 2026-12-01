import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import { Public } from '../../common/decorators/public.decorator';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { AdminService } from './admin.service';
import { UpdateUserPreferencesDto } from './dto/admin.dto';

@ApiTags('Mobile App Config & Preferences')
@Controller('app')
export class AppConfigController {
  constructor(private readonly adminService: AdminService) {}

  @Public()
  @Get('config')
  @ApiOperation({ summary: 'Get public mobile app config (maintenance mode, support email, version)' })
  getConfig() {
    return this.adminService.getPublicAppConfig();
  }

  @Patch('preferences')
  @ApiBearerAuth('JWT-auth')
  @Roles(UserRole.USER, ...ADMIN_ROLES)
  @ApiOperation({ summary: 'Update mobile user preferences (country, segment, language, notifications)' })
  updatePreferences(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: UpdateUserPreferencesDto,
  ) {
    return this.adminService.updateUserPreferences(user.id, dto);
  }
}
