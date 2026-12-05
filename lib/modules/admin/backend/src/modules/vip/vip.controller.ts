import { Controller, Get, Header, Param, Query } from '@nestjs/common';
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
  @Header('Cache-Control', 'no-store, no-cache, must-revalidate, proxy-revalidate')
  @Header('Pragma', 'no-cache')
  @ApiOperation({ summary: 'List published VIP numbers for mobile app' })
  async findAll(@Query() query: VipQueryDto) {
    const res = await this.vipService.findAll(query, true);
    return res.items;
  }

  @Get(':segment')
  @Header('Cache-Control', 'no-store, no-cache, must-revalidate, proxy-revalidate')
  @Header('Pragma', 'no-cache')
  @ApiOperation({ summary: 'Get published VIP numbers for a specific segment' })
  findBySegment(@Param('segment') segment: string) {
    return this.vipService.findBySegment(segment, true);
  }
}
