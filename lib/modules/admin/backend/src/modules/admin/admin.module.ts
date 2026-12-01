import { Module } from '@nestjs/common';
import { AdminDashboardController } from './admin-dashboard.controller';
import { AdminSettingsController } from './admin-settings.controller';
import { AdminService } from './admin.service';
import { AppConfigController } from './app-config.controller';

@Module({
  controllers: [
    AdminDashboardController,
    AdminSettingsController,
    AppConfigController,
  ],
  providers: [AdminService],
  exports: [AdminService],
})
export class AdminModule {}
