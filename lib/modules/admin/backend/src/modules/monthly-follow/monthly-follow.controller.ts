import { Controller, Get, Query } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { MonthlyFollowQueryDto } from './dto/monthly-follow.dto';
import { MonthlyFollowService } from './monthly-follow.service';

@ApiTags('Mobile Monthly Follow')
@Public()
@Controller('monthly-follow')
export class MonthlyFollowController {
  constructor(private readonly monthlyFollowService: MonthlyFollowService) {}

  @Get()
  @ApiOperation({ summary: 'Get weekly/monthly follow number image and entries' })
  async getMonthlyFollow(@Query() query: MonthlyFollowQueryDto) {
    const res = await this.monthlyFollowService.getMonthlyFollow(query);
    const imagesMap: Record<string, string> = {};
    for (const img of res.images) {
      if (img.keyName && img.imageUrl) {
        imagesMap[img.keyName] = img.imageUrl;
      }
      if (img.segment && img.imageUrl) {
        imagesMap[img.segment] = img.imageUrl;
      }
    }
    return {
      ...res,
      images: imagesMap,
      imageItems: res.images,
    };
  }
}
