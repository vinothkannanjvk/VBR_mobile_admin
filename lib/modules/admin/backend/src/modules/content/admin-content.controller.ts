import { Body, Controller, Get, Param, Post, Put } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { ContentType } from '@prisma/client';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import {
  ADMIN_ROLES,
  CONTENT_EDITOR_ROLES,
  Roles,
} from '../../common/decorators/roles.decorator';
import { ContentService } from './content.service';
import { SaveContentDto } from './dto/content.dto';

@ApiTags('Admin App Content')
@ApiBearerAuth('JWT-auth')
@Controller('admin/content')
export class AdminContentController {
  constructor(private readonly contentService: ContentService) {}

  @Get()
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List all app content blocks' })
  findAll() {
    return this.contentService.findAll();
  }

  @Get(':contentType')
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'Get app content block by type' })
  findOne(@Param('contentType') contentType: string) {
    return this.contentService.findByType(contentType);
  }

  @Post()
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Create or update app content block' })
  save(@Body() dto: SaveContentDto, @CurrentUser() user: AuthenticatedUser) {
    return this.contentService.save(dto, user.name, user.id);
  }

  @Put(':contentType')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Update app content block by type' })
  update(
    @Param('contentType') contentType: ContentType,
    @Body() dto: SaveContentDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.contentService.save({ ...dto, contentType }, user.name, user.id);
  }
}
