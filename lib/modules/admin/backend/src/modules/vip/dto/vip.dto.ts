import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CountryCode, PublishStatus } from '@prisma/client';
import { IsArray, IsEnum, IsOptional, IsString } from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class VipQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({ description: 'Malaysia | Singapore | India or country code' })
  @IsOptional()
  @IsString()
  country?: string;

  @ApiPropertyOptional({ example: 'mpt' })
  @IsOptional()
  @IsString()
  segment?: string;

  @ApiPropertyOptional({ example: '4D' })
  @IsOptional()
  @IsString()
  type?: string;

  @ApiPropertyOptional({ enum: PublishStatus })
  @IsOptional()
  @IsEnum(PublishStatus)
  status?: PublishStatus;
}

export class UpsertVipDto {
  @ApiProperty({ example: 'Malaysia' })
  @IsString()
  country!: string;

  @ApiProperty({ enum: CountryCode, example: CountryCode.malaysia })
  @IsEnum(CountryCode)
  countryType!: CountryCode;

  @ApiProperty({ example: 'Magnum / Sports Toto / MPT' })
  @IsString()
  provider!: string;

  @ApiProperty({ example: 'mpt' })
  @IsString()
  segment!: string;

  @ApiProperty({ example: '24 Nov 2026' })
  @IsString()
  date!: string;

  @ApiPropertyOptional({ example: ['0875', '9087', '7806'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  numbers?: string[];

  @ApiPropertyOptional({ example: ['087', '908', '780'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  numbers3D?: string[];

  @ApiPropertyOptional({ enum: PublishStatus, default: PublishStatus.Published })
  @IsOptional()
  @IsEnum(PublishStatus)
  status?: PublishStatus = PublishStatus.Published;

  @ApiPropertyOptional({ example: 'Focus', default: 'Focus' })
  @IsOptional()
  @IsString()
  type?: string = 'Focus';

  @ApiPropertyOptional({ example: '9087' })
  @IsOptional()
  @IsString()
  todayFocus?: string;

  @ApiPropertyOptional({ example: '0' })
  @IsOptional()
  @IsString()
  allBoard?: string;

  @ApiPropertyOptional({ example: '140' })
  @IsOptional()
  @IsString()
  abc?: string;

  @ApiPropertyOptional({ example: '10, 14, 40' })
  @IsOptional()
  @IsString()
  abAcBc?: string;

  @ApiPropertyOptional({ example: '3140' })
  @IsOptional()
  @IsString()
  d4?: string;
}
