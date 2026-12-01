import { Body, Controller, Delete, Get, Param, Post, Put, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import {
  ADMIN_ROLES,
  CONTENT_EDITOR_ROLES,
  Roles,
} from '../../common/decorators/roles.decorator';
import { CreateProofDto, ResultsQueryDto, SaveResultDto } from './dto/results.dto';
import { ResultsService } from './results.service';

@ApiTags('Admin Results & Proof')
@ApiBearerAuth('JWT-auth')
@Controller('admin/results')
export class AdminResultsController {
  constructor(private readonly resultsService: ResultsService) {}

  @Get()
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List all draw results (Draft & Published) for admin panel' })
  findAll(@Query() query: ResultsQueryDto) {
    return this.resultsService.findResults(query, false);
  }

  @Post()
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Create or update draw result & proof' })
  saveResult(@Body() dto: SaveResultDto, @CurrentUser() user: AuthenticatedUser) {
    return this.resultsService.saveResult(dto, user.name, user.id);
  }

  @Put(':id')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Update draw result by ID' })
  updateResult(
    @Param('id') id: string,
    @Body() dto: SaveResultDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.resultsService.saveResult({ ...dto, id }, user.name, user.id);
  }

  @Delete(':id')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Delete draw result by ID' })
  deleteResult(@Param('id') id: string) {
    return this.resultsService.deleteResult(id);
  }

  @Get('proofs')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List winning proof entries' })
  findProofs(@Query() query: ResultsQueryDto) {
    return this.resultsService.findProofs(query);
  }

  @Post('proofs')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Create a winning proof entry' })
  createProof(@Body() dto: CreateProofDto, @CurrentUser() user: AuthenticatedUser) {
    return this.resultsService.createProof(dto, user.name, user.id);
  }

  @Delete('proofs/:id')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Delete a winning proof entry' })
  deleteProof(@Param('id') id: string) {
    return this.resultsService.deleteProof(id);
  }
}
