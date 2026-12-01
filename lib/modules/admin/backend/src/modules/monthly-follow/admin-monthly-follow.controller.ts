import { Body, Controller, Delete, Get, Param, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import {
  ADMIN_ROLES,
  CONTENT_EDITOR_ROLES,
  Roles,
} from '../../common/decorators/roles.decorator';
import {
  CreateFollowNumberDto,
  MonthlyFollowQueryDto,
  SaveFollowImageDto,
} from './dto/monthly-follow.dto';
import { MonthlyFollowService } from './monthly-follow.service';

@ApiTags('Admin Weekly & Monthly Follow')
@ApiBearerAuth('JWT-auth')
@Controller('admin/monthly-follow')
export class AdminMonthlyFollowController {
  constructor(private readonly monthlyFollowService: MonthlyFollowService) {}

  @Get()
  @Roles(...ADMIN_ROLES)
  @ApiOperation({ summary: 'List follow images and numbers for admin panel' })
  getAll(@Query() query: MonthlyFollowQueryDto) {
    return this.monthlyFollowService.getMonthlyFollow(query);
  }

  @Post('images')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Save or replace a segment follow number image' })
  saveImage(@Body() dto: SaveFollowImageDto, @CurrentUser() user: AuthenticatedUser) {
    return this.monthlyFollowService.saveFollowImage(dto, user.name, user.id);
  }

  @Delete('images/:keyName')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Remove a segment follow number image' })
  deleteImage(@Param('keyName') keyName: string) {
    return this.monthlyFollowService.deleteFollowImage(keyName);
  }

  @Post('numbers')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Add a follow number row' })
  addNumber(@Body() dto: CreateFollowNumberDto) {
    return this.monthlyFollowService.addFollowNumber(dto);
  }

  @Delete('numbers/:id')
  @Roles(...CONTENT_EDITOR_ROLES)
  @ApiOperation({ summary: 'Delete a follow number row' })
  deleteNumber(@Param('id') id: string) {
    return this.monthlyFollowService.deleteFollowNumber(id);
  }
}
