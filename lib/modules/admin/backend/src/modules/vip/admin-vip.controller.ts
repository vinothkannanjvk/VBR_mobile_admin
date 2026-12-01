import { Body, Controller, Delete, Get, Param, Post, Put, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import {
  ADMIN_ROLES,
  CONTENT_EDITOR_ROLES,
  Roles,
} from '../../common/decorators/roles.decorator';
import { UpsertVipDto, VipQueryDto } from './dto/vip.dto';
import { VipService } from './vip.service';

@ApiTags('Admin VIP Numbers')
@ApiBearerAuth('JWT-auth')
@Controller('admin/vip')
export class AdminVipController {
  constructor(private readonly vipService: VipService) {}

  @Get()
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List all VIP entries for admin panel' })
  findAll(@Query() query: VipQueryDto) {
    return this.vipService.findAll(query, false);
  }

  @Post()
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Create or update VIP numbers for a segment' })
  upsert(@Body() dto: UpsertVipDto, @CurrentUser() user: AuthenticatedUser) {
    return this.vipService.upsert(dto, user.name, user.id);
  }

  @Put(':id')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Update a VIP record by ID' })
  update(
    @Param('id') id: string,
    @Body() dto: Partial<UpsertVipDto>,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.vipService.updateById(id, dto, user.name, user.id);
  }

  @Delete(':id')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Delete a VIP record by ID' })
  remove(@Param('id') id: string) {
    return this.vipService.remove(id);
  }
}
