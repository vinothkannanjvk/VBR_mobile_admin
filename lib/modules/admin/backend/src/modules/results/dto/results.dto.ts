import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { CountryCode, PublishStatus } from '@prisma/client';
import { IsArray, IsBoolean, IsEnum, IsOptional, IsString } from 'class-validator';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class ResultsQueryDto extends PaginationQueryDto {
  @ApiPropertyOptional({ description: 'All | Malaysia | Singapore | India' })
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

  @ApiPropertyOptional({ description: 'latest | all' })
  @IsOptional()
  @IsString()
  tab?: string;

  @ApiPropertyOptional({ enum: PublishStatus })
  @IsOptional()
  @IsEnum(PublishStatus)
  status?: PublishStatus;
}

export class SaveResultDto {
  @ApiPropertyOptional({ description: 'Existing result ID when updating' })
  @IsOptional()
  @IsString()
  id?: string;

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

  @ApiPropertyOptional({ example: '4D', default: '4D' })
  @IsOptional()
  @IsString()
  type?: string = '4D';

  @ApiProperty({ example: '24 Nov 2026' })
  @IsString()
  drawDate!: string;

  @ApiProperty({ example: '9087' })
  @IsString()
  firstPrize!: string;

  @ApiProperty({ example: '7806' })
  @IsString()
  secondPrize!: string;

  @ApiProperty({ example: '0875' })
  @IsString()
  thirdPrize!: string;

  @ApiPropertyOptional({ example: 'Malaysia 4D' })
  @IsOptional()
  @IsString()
  title?: string;

  @ApiPropertyOptional({ example: '1st: 9087' })
  @IsOptional()
  @IsString()
  prize?: string;

  @ApiPropertyOptional({ example: 'Malaysia' })
  @IsOptional()
  @IsString()
  filterCategory?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  proofUrl?: string;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  proofUrls?: string[];

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  documentName?: string;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  documentNames?: string[];

  @ApiPropertyOptional({ default: '' })
  @IsOptional()
  @IsString()
  caption?: string = '';

  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  isLatest?: boolean = true;

  @ApiPropertyOptional({ enum: PublishStatus, default: PublishStatus.Published })
  @IsOptional()
  @IsEnum(PublishStatus)
  status?: PublishStatus = PublishStatus.Published;
}

export class CreateProofDto {
  @ApiProperty({ enum: CountryCode, example: CountryCode.malaysia })
  @IsEnum(CountryCode)
  country!: CountryCode;

  @ApiPropertyOptional({ example: 'mpt' })
  @IsOptional()
  @IsString()
  segment?: string;

  @ApiProperty({ example: '24 Nov 2026' })
  @IsString()
  date!: string;

  @ApiProperty({ example: 'Malaysia 4D (Magnum)' })
  @IsString()
  market!: string;

  @ApiProperty({ example: '9087' })
  @IsString()
  predicted!: string;

  @ApiProperty({ example: '1st Prize: 9087' })
  @IsString()
  result!: string;

  @ApiProperty({ example: '100% DIRECT HIT' })
  @IsString()
  status!: string;

  @ApiPropertyOptional({ example: '#00E676' })
  @IsOptional()
  @IsString()
  badgeColor?: string = '#00E676';

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  proofUrl?: string;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  proofUrls?: string[];

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  documentName?: string;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  documentNames?: string[];
}
