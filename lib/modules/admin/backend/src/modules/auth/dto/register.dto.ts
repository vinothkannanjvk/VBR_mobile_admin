import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsEmail,
  IsNotEmpty,
  IsOptional,
  IsString,
  MinLength,
} from 'class-validator';

export class RegisterDto {
  @ApiProperty({ example: 'Vinoth Kannan' })
  @IsString()
  @IsNotEmpty()
  @MinLength(2)
  fullName!: string;

  @ApiProperty({ example: 'user@vbranalyst.com' })
  @IsEmail()
  email!: string;

  @ApiProperty({ example: '+91 98765 42120' })
  @IsString()
  @IsNotEmpty()
  @MinLength(7)
  phone!: string;

  @ApiPropertyOptional({ example: '+91 98765 42120' })
  @IsOptional()
  @IsString()
  mobileNumber?: string;

  @ApiPropertyOptional({ example: '+91' })
  @IsOptional()
  @IsString()
  countryCode?: string;

  @ApiProperty({ example: 'password123', minLength: 6 })
  @IsString()
  @MinLength(6)
  password!: string;

  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  agreeToTerms?: boolean = true;
}
