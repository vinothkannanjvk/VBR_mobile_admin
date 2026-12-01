import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { AdminService } from './admin.service';
import { DashboardUsersQueryDto } from './dto/admin.dto';

@ApiTags('Admin Dashboard')
@ApiBearerAuth('JWT-auth')
@Roles(...ADMIN_ROLES)
@Controller('admin/dashboard')
export class AdminDashboardController {
  constructor(private readonly adminService: AdminService) {}

  @Get()
  @ApiOperation({ summary: 'Get admin dashboard KPIs, country summaries, and user activity feed' })
  getDashboard(@Query() query: DashboardUsersQueryDto) {
    return this.adminService.getDashboard(query);
  }

  @Get('users')
  @ApiOperation({ summary: 'Search and filter mobile user login activity table' })
  getUsers(@Query() query: DashboardUsersQueryDto) {
    return this.adminService.getUserActivities(query);
  }
}
