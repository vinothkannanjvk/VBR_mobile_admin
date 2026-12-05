import { Controller, Get, Query } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { ResultsQueryDto } from './dto/results.dto';
import { ResultsService } from './results.service';

@ApiTags('Mobile Results & Proofs')
@Public()
@Controller('results')
export class ResultsController {
  constructor(private readonly resultsService: ResultsService) {}

  @Get()
  @ApiOperation({ summary: 'List published draw results (Latest & All tabs)' })
  async findAll(@Query() query: ResultsQueryDto) {
    const res = await this.resultsService.findResults(query, true);
    return res.items.map((item) => ({
      ...item,
      countryName: item.country,
      country: item.countryType,
      date: item.drawDate,
    }));
  }

  @Get('proofs')
  @ApiOperation({ summary: 'List verified winning proofs for Result Proof screen' })
  async findProofs(@Query() query: ResultsQueryDto) {
    const res = await this.resultsService.findProofs(query);
    return res.items;
  }
}
