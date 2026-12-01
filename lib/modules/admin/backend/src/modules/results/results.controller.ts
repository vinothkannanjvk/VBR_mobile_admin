import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { ResultsQueryDto } from './dto/results.dto';
import { ResultsService } from './results.service';

@ApiTags('Mobile Results & Proofs')
@ApiBearerAuth('JWT-auth')
@Roles(UserRole.USER, ...ADMIN_ROLES)
@Controller('results')
export class ResultsController {
  constructor(private readonly resultsService: ResultsService) {}

  @Get()
  @ApiOperation({ summary: 'List published draw results (Latest & All tabs)' })
  findAll(@Query() query: ResultsQueryDto) {
    return this.resultsService.findResults(query, true);
  }

  @Get('proofs')
  @ApiOperation({ summary: 'List verified winning proofs for Result Proof screen' })
  findProofs(@Query() query: ResultsQueryDto) {
    return this.resultsService.findProofs(query);
  }
}
