import { Module } from '@nestjs/common';
import { AdminResultsController } from './admin-results.controller';
import { ResultsController } from './results.controller';
import { ResultsService } from './results.service';

@Module({
  controllers: [ResultsController, AdminResultsController],
  providers: [ResultsService],
  exports: [ResultsService],
})
export class ResultsModule {}
