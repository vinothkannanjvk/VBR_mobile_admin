import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { NotificationStatus } from '@prisma/client';
import { IsBoolean, IsEnum, IsOptional, IsString, MaxLength } from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class NotificationsQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({ example: 'Malaysia' })
  @IsOptional()
  @IsString()
  audience?: string;

  @ApiPropertyOptional({
    example: 'Malaysia',
    description: 'Alias for audience used by the mobile app',
  })
  @IsOptional()
  @IsString()
  country?: string;

  @ApiPropertyOptional({ enum: NotificationStatus })
  @IsOptional()
  @IsEnum(NotificationStatus)
  status?: NotificationStatus;
}

export class CreateNotificationDto {
  @ApiProperty({ example: "Today's 4D Prediction", maxLength: 80 })
  @IsString()
  @MaxLength(80)
  title!: string;

  @ApiProperty({
    example: "Today's focus number is 9087. Check the prediction list now!",
    maxLength: 200,
  })
  @IsString()
  @MaxLength(200)
  message!: string;

  @ApiPropertyOptional({
    example: 'All Countries',
    default: 'All Countries',
    description: 'All Countries | Malaysia | Singapore | India',
  })
  @IsOptional()
  @IsString()
  audience?: string = 'All Countries';

  @ApiPropertyOptional({ default: false })
  @IsOptional()
  @IsBoolean()
  isScheduled?: boolean = false;

  @ApiPropertyOptional({ example: '24 Nov 2026, 10:30 AM' })
  @IsOptional()
  @IsString()
  scheduledTime?: string;

  @ApiPropertyOptional({ example: 'prediction' })
  @IsOptional()
  @IsString()
  iconType?: string = 'prediction';

  @ApiPropertyOptional({ example: '#FFD54F' })
  @IsOptional()
  @IsString()
  iconColor?: string = '#FFD54F';
}
