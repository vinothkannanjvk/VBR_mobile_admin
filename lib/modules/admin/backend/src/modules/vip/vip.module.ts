import { Module } from '@nestjs/common';
import { AdminVipController } from './admin-vip.controller';
import { VipController } from './vip.controller';
import { VipService } from './vip.service';

@Module({
  controllers: [VipController, AdminVipController],
  providers: [VipService],
  exports: [VipService],
})
export class VipModule {}
