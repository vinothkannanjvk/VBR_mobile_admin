import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { ContentType } from '@prisma/client';
import { IsEnum, IsOptional, IsString, MaxLength } from 'class-validator';

export class SaveContentDto {
  @ApiProperty({ enum: ContentType, example: ContentType.about_us })
  @IsEnum(ContentType)
  contentType!: ContentType;

  @ApiProperty({ example: 'About Us', maxLength: 100 })
  @IsString()
  @MaxLength(100)
  title!: string;

  @ApiProperty({ example: 'VBR is a prediction and results information platform...', maxLength: 5000 })
  @IsString()
  @MaxLength(5000)
  content!: string;

  @ApiPropertyOptional({ example: 'assets/images/vbr_logo.png' })
  @IsOptional()
  @IsString()
  logoUrl?: string;
}
