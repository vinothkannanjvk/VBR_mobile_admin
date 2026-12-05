import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { VipQueryDto } from './dto/vip.dto';
import { VipService } from './vip.service';

@ApiTags('Mobile VIP Numbers')
@Public()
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
