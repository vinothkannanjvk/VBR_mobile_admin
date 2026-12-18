import { Body, Controller, Delete, Get, Post, Query } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import {
  NotificationsQueryDto,
  RegisterDeviceTokenDto,
  UnregisterDeviceTokenDto,
} from './dto/notifications.dto';
import { NotificationsService } from './notifications.service';

@ApiTags('Mobile Notifications')
@Public()
@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  @ApiOperation({ summary: 'List sent notifications for mobile app feed' })
  async findAll(@Query() query: NotificationsQueryDto) {
    const res = await this.notificationsService.findForMobile(query);
    return res.items;
  }

  @Post('device-token')
  @ApiOperation({ summary: 'Register or refresh mobile FCM device token' })
  registerDeviceToken(@Body() dto: RegisterDeviceTokenDto) {
    return this.notificationsService.registerDeviceToken(dto);
  }

  @Delete('device-token')
  @ApiOperation({ summary: 'Unregister mobile FCM device token' })
  unregisterDeviceToken(@Body() dto: UnregisterDeviceTokenDto) {
    return this.notificationsService.unregisterDeviceToken(dto.token);
  }

  @Post('read')
  @ApiOperation({ summary: 'Acknowledge notification read state from mobile app' })
  markRead(@Body() body: { id?: string }) {
    return { success: true, id: body?.id ?? 'all' };
  }
}
