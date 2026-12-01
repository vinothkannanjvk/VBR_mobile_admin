import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { VipQueryDto } from './dto/vip.dto';
import { VipService } from './vip.service';

@ApiTags('Mobile VIP Numbers')
@ApiBearerAuth('JWT-auth')
@Roles(UserRole.USER, ...ADMIN_ROLES)
@Controller('vip')
export class VipController {
  constructor(private readonly vipService: VipService) {}

  @Get()
  @ApiOperation({ summary: 'List published VIP numbers for mobile app' })
  findAll(@Query() query: VipQueryDto) {
    return this.vipService.findAll(query, true);
  }

  @Get(':segment')
  @ApiOperation({ summary: 'Get published VIP numbers for a specific segment' })
  findBySegment(@Param('segment') segment: string) {
    return this.vipService.findBySegment(segment, true);
  }
}
