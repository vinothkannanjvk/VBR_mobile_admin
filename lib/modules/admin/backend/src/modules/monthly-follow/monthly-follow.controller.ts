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
    const imageListsMap: Record<string, string[]> = {};
    for (const img of res.images) {
      const urls = (img.imageUrls && img.imageUrls.length > 0)
        ? img.imageUrls
        : (img.imageUrl ? [img.imageUrl] : []);
      if (img.keyName && urls.length > 0) {
        imagesMap[img.keyName] = urls[0];
        imageListsMap[img.keyName] = urls;
      }
      if (img.segment && urls.length > 0) {
        imagesMap[img.segment] = urls[0];
        imageListsMap[img.segment] = urls;
      }
    }
    return {
      ...res,
      images: imagesMap,
      imageLists: imageListsMap,
      imageItems: res.images,
    };
  }
}
