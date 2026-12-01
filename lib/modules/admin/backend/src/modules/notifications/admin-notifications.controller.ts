import { Body, Controller, Delete, Get, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import {
  ADMIN_ROLES,
  NOTIFICATION_EDITOR_ROLES,
  Roles,
} from '../../common/decorators/roles.decorator';
import { CreateNotificationDto, NotificationsQueryDto } from './dto/notifications.dto';
import { NotificationsService } from './notifications.service';

@ApiTags('Admin Notifications')
@ApiBearerAuth('JWT-auth')
@Controller('admin/notifications')
export class AdminNotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List all sent & scheduled notifications' })
  findAll(@Query() query: NotificationsQueryDto) {
    return this.notificationsService.findAllAdmin(query);
  }

  @Get(':id')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'Get notification details by ID' })
  findOne(@Param('id') id: string) {
    return this.notificationsService.findOne(id);
  }

  @Post()
  @Roles(...NOTIFICATION_EDITOR_ROLES)
  @ApiOperation({ summary: 'Send or schedule a push notification' })
  create(@Body() dto: CreateNotificationDto, @CurrentUser() user: AuthenticatedUser) {
    return this.notificationsService.create(dto, user.name, user.id);
  }

  @Delete(':id')
  @Roles(...NOTIFICATION_EDITOR_ROLES)
  @ApiOperation({ summary: 'Delete a notification record' })
  remove(@Param('id') id: string) {
    return this.notificationsService.remove(id);
  }
}
