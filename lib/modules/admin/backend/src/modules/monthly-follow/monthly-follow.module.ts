import { Module } from '@nestjs/common';
import { AdminMonthlyFollowController } from './admin-monthly-follow.controller';
import { MonthlyFollowController } from './monthly-follow.controller';
import { MonthlyFollowService } from './monthly-follow.service';

@Module({
  controllers: [MonthlyFollowController, AdminMonthlyFollowController],
  providers: [MonthlyFollowService],
  exports: [MonthlyFollowService],
})
export class MonthlyFollowModule {}
