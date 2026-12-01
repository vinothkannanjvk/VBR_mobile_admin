import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { NotificationsQueryDto } from './dto/notifications.dto';
import { NotificationsService } from './notifications.service';

@ApiTags('Mobile Notifications')
@ApiBearerAuth('JWT-auth')
@Roles(UserRole.USER, ...ADMIN_ROLES)
@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  @ApiOperation({ summary: 'List sent notifications for mobile app feed' })
  findAll(@Query() query: NotificationsQueryDto) {
    return this.notificationsService.findForMobile(query);
  }
}
