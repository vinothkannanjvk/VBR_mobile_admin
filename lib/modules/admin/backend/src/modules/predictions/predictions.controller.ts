import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { PredictionQueryDto } from './dto/prediction.dto';
import { PredictionsService } from './predictions.service';

@ApiTags('Mobile Predictions')
@Public()
@Controller('predictions')
export class PredictionsController {
  constructor(private readonly predictionsService: PredictionsService) {}

  @Get()
  @ApiOperation({ summary: 'List published predictions for mobile app' })
  async findAll(@Query() query: PredictionQueryDto) {
    const res = await this.predictionsService.findPublished(query);
    return res.items;
  }

  @Get(':segment')
  @ApiOperation({ summary: 'Get published prediction for a specific segment' })
  findOne(@Param('segment') segment: string) {
    return this.predictionsService.findBySegment(segment, true);
  }
}
