import { Module } from '@nestjs/common';
import { PublicUploadsController, UploadsController } from './uploads.controller';
import { UploadsService } from './uploads.service';

@Module({
  controllers: [UploadsController, PublicUploadsController],
  providers: [UploadsService],
  exports: [UploadsService],
})
export class UploadsModule {}
