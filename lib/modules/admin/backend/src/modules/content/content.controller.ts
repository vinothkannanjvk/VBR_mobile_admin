import { Controller, Get, Param } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { Public } from '../../common/decorators/public.decorator';
import { ContentService } from './content.service';

@ApiTags('Public App Content')
@Public()
@Controller('content')
export class ContentController {
  constructor(private readonly contentService: ContentService) {}

  @Get()
  @ApiOperation({ summary: 'Get all public app content (Welcome, About Us, Terms, Privacy)' })
  findAll() {
    return this.contentService.findAll();
  }

  @Get(':contentType')
  @ApiOperation({ summary: 'Get app content by type (welcome | about_us | terms | privacy)' })
  findOne(@Param('contentType') contentType: string) {
    return this.contentService.findByType(contentType);
  }
}
