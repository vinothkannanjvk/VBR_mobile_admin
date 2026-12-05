import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { NotificationsQueryDto } from './dto/notifications.dto';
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

  @Post('read')
  @ApiOperation({ summary: 'Acknowledge notification read state from mobile app' })
  markRead(@Body() body: { id?: string }) {
    return { success: true, id: body?.id ?? 'all' };
  }
}
