import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CountryCode, PublishStatus } from '@prisma/client';
import { IsArray, IsEnum, IsOptional, IsString, Matches } from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class PredictionQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({ enum: CountryCode })
  @IsOptional()
  @IsEnum(CountryCode)
  country?: CountryCode;

  @ApiPropertyOptional({ example: 'mpt' })
  @IsOptional()
  @IsString()
  segment?: string;

  @ApiPropertyOptional({ enum: PublishStatus })
  @IsOptional()
  @IsEnum(PublishStatus)
  status?: PublishStatus;
}

export class UpsertPredictionDto {
  @ApiProperty({
    example: 'mpt',
    description: 'mpt | daily_draw | east_malaysia | singapore_pools | kerala_dear',
  })
  @IsString()
  segment!: string;

  @ApiProperty({ enum: CountryCode, example: CountryCode.malaysia })
  @IsEnum(CountryCode)
  country!: CountryCode;

  @ApiProperty({ example: 'Malaysia' })
  @IsString()
  countryName!: string;

  @ApiProperty({ example: '16 / 11 / 26' })
  @IsString()
  date!: string;

  @ApiPropertyOptional({ example: ['0875', '9081', '7806'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  baseNumbers?: string[];

  @ApiPropertyOptional({ example: ['087', '908', '780'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  numbers3D?: string[];

  @ApiPropertyOptional({ example: '087' })
  @IsOptional()
  @IsString()
  extra3D?: string;

  @ApiProperty({ example: '9087' })
  @IsString()
  @Matches(/^(?=.*\d)[\d*]+(?:\s*,\s*(?=.*\d)[\d*]+)*$/, {
    message: 'todayFocus must contain digits (0-9) and optional * (comma-separated for multiple)',
  })
  todayFocus!: string;

  @ApiPropertyOptional({ example: 'MPT' })
  @IsOptional()
  @IsString()
  focusLabel?: string;

  @ApiPropertyOptional({ example: ['192', '087', '614', '835'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  abcNumbers?: string[];

  @ApiPropertyOptional({ example: ['5192', '9087', '3614', '8835'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  numbers4D?: string[];

  @ApiPropertyOptional({ enum: PublishStatus, default: PublishStatus.Published })
  @IsOptional()
  @IsEnum(PublishStatus)
  status?: PublishStatus = PublishStatus.Published;
}
