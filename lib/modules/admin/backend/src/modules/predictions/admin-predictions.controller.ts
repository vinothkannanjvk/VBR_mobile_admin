import { Body, Controller, Delete, Get, Param, Post, Put, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import {
  ADMIN_ROLES,
  CONTENT_EDITOR_ROLES,
  Roles,
} from '../../common/decorators/roles.decorator';
import { PredictionQueryDto, UpsertPredictionDto } from './dto/prediction.dto';
import { PredictionsService } from './predictions.service';

@ApiTags('Admin Predictions')
@ApiBearerAuth('JWT-auth')
@Controller('admin/predictions')
export class AdminPredictionsController {
  constructor(private readonly predictionsService: PredictionsService) {}

  @Get()
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List all predictions (Draft & Published) for admin panel' })
  findAll(@Query() query: PredictionQueryDto) {
    return this.predictionsService.findAllAdmin(query);
  }

  @Get(':segment')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'Get prediction by segment for admin editing' })
  findOne(@Param('segment') segment: string) {
    return this.predictionsService.findBySegment(segment, false);
  }

  @Post()
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Create or update prediction numbers for a segment' })
  upsert(@Body() dto: UpsertPredictionDto, @CurrentUser() user: AuthenticatedUser) {
    return this.predictionsService.upsert(dto, user.name, user.id);
  }

  @Put(':segment')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Update prediction numbers for a segment' })
  update(
    @Param('segment') segment: string,
    @Body() dto: UpsertPredictionDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.predictionsService.upsert({ ...dto, segment }, user.name, user.id);
  }

  @Delete(':segment')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Delete a segment prediction' })
  remove(@Param('segment') segment: string) {
    return this.predictionsService.deleteBySegment(segment);
  }
}
