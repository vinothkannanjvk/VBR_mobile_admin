import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CountryCode } from '@prisma/client';
import {
  IsBoolean,
  IsEmail,
  IsEnum,
  IsOptional,
  IsString,
  MinLength,
} from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class DashboardUsersQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({
    description: 'All | Today | Yesterday | Last 7 Days | Custom',
    default: 'All',
  })
  @IsOptional()
  @IsString()
  dateFilter?: string = 'All';

  @ApiPropertyOptional({
    description: 'ISO date (YYYY-MM-DD) when dateFilter is Custom',
    example: '2026-11-25',
  })
  @IsOptional()
  @IsString()
  customDate?: string;
}

export class UpdateAdminProfileDto {
  @ApiProperty({ example: 'Admin' })
  @IsString()
  name!: string;

  @ApiProperty({ example: 'admin@vbr.com' })
  @IsEmail()
  email!: string;
}

export class ChangePasswordDto {
  @ApiProperty({ minLength: 5 })
  @IsString()
  @MinLength(5)
  currentPassword!: string;

  @ApiProperty({ minLength: 6 })
  @IsString()
  @MinLength(6)
  newPassword!: string;
}

export class UpdateAppSettingsDto {
  @ApiProperty({ example: 'support@vbr.com' })
  @IsEmail()
  supportEmail!: string;

  @ApiProperty({ example: false })
  @IsBoolean()
  maintenanceMode!: boolean;
}

export class ToggleRoleDto {
  @ApiProperty({ example: true })
  @IsBoolean()
  isActive!: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  description?: string;
}

export class UpdateUserPreferencesDto {
  @ApiPropertyOptional({ enum: CountryCode })
  @IsOptional()
  @IsEnum(CountryCode)
  selectedCountry?: CountryCode;

  @ApiPropertyOptional({ example: 'mpt' })
  @IsOptional()
  @IsString()
  selectedSegment?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  notificationsEnabled?: boolean;

  @ApiPropertyOptional({ example: 'English' })
  @IsOptional()
  @IsString()
  language?: string;
}
