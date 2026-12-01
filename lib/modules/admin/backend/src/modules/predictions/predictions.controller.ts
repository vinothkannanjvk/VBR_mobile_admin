import { Controller, Get, Param, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { PredictionQueryDto } from './dto/prediction.dto';
import { PredictionsService } from './predictions.service';

@ApiTags('Mobile Predictions')
@ApiBearerAuth('JWT-auth')
@Roles(UserRole.USER, ...ADMIN_ROLES)
@Controller('predictions')
export class PredictionsController {
  constructor(private readonly predictionsService: PredictionsService) {}

  @Get()
  @ApiOperation({ summary: 'List published predictions for mobile app' })
  findAll(@Query() query: PredictionQueryDto) {
    return this.predictionsService.findPublished(query);
  }

  @Get(':segment')
  @ApiOperation({ summary: 'Get published prediction for a specific segment' })
  findOne(@Param('segment') segment: string) {
    return this.predictionsService.findBySegment(segment, true);
  }
}
