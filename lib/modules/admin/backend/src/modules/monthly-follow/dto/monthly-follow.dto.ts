import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CountryCode } from '@prisma/client';
import { IsBoolean, IsEnum, IsInt, IsOptional, IsString, Min } from 'class-validator';

export class MonthlyFollowQueryDto {
  @ApiPropertyOptional({ description: 'malaysia | singapore | india' })
  @IsOptional()
  @IsString()
  country?: string;

  @ApiPropertyOptional({ example: 'mpt' })
  @IsOptional()
  @IsString()
  segment?: string;

  @ApiPropertyOptional({ example: 'November 2026' })
  @IsOptional()
  @IsString()
  month?: string;
}

export class SaveFollowImageDto {
  @ApiProperty({ example: 'Malaysia_mpt' })
  @IsString()
  keyName!: string;

  @ApiProperty({ enum: CountryCode, example: CountryCode.malaysia })
  @IsEnum(CountryCode)
  countryType!: CountryCode;

  @ApiProperty({ example: 'mpt' })
  @IsString()
  segment!: string;

  @ApiProperty({ example: 'Magnum, Da Ma Cai, Sports Toto, MPT' })
  @IsString()
  title!: string;

  @ApiProperty({ example: 'https://storage.example.com/vbr/mpt_follow.jpg' })
  @IsString()
  imageUrl!: string;

  @ApiProperty({ example: 'MPT_Follow_Number.jpg' })
  @IsString()
  documentName!: string;

  @ApiPropertyOptional({ example: 'November 2026' })
  @IsOptional()
  @IsString()
  month?: string = 'November 2026';

  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean = true;
}

export class CreateFollowNumberDto {
  @ApiProperty({ enum: CountryCode, default: CountryCode.malaysia })
  @IsEnum(CountryCode)
  country!: CountryCode;

  @ApiProperty({ example: 'mpt' })
  @IsString()
  segment!: string;

  @ApiProperty({ example: 'November 2026' })
  @IsString()
  month!: string;

  @ApiProperty({ example: '01 Nov' })
  @IsString()
  dateLabel!: string;

  @ApiProperty({ example: '9087' })
  @IsString()
  number!: string;

  @ApiPropertyOptional({ default: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  sortOrder?: number = 0;
}
