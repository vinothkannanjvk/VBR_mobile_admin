import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { ADMIN_ROLES, Roles } from '../../common/decorators/roles.decorator';
import { MonthlyFollowQueryDto } from './dto/monthly-follow.dto';
import { MonthlyFollowService } from './monthly-follow.service';

@ApiTags('Mobile Monthly Follow')
@ApiBearerAuth('JWT-auth')
@Roles(UserRole.USER, ...ADMIN_ROLES)
@Controller('monthly-follow')
export class MonthlyFollowController {
  constructor(private readonly monthlyFollowService: MonthlyFollowService) {}

  @Get()
  @ApiOperation({ summary: 'Get weekly/monthly follow number image and entries' })
  getMonthlyFollow(@Query() query: MonthlyFollowQueryDto) {
    return this.monthlyFollowService.getMonthlyFollow(query);
  }
}
