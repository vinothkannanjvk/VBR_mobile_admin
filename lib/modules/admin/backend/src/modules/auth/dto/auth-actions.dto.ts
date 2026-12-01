import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty, IsString, MinLength } from 'class-validator';

export class AdminLoginDto {
  @ApiProperty({ example: 'admin@vbr.com' })
  @IsEmail()
  email!: string;

  @ApiProperty({ example: 'admin123', minLength: 5 })
  @IsString()
  @MinLength(5)
  password!: string;
}

export class ForgotPasswordDto {
  @ApiProperty({ example: 'vip@vbranalyst.com', description: 'Registered email or mobile number' })
  @IsString()
  @IsNotEmpty()
  identifier!: string;
}

export class ResetPasswordDto {
  @ApiProperty({ description: 'Password reset token' })
  @IsString()
  @IsNotEmpty()
  token!: string;

  @ApiProperty({ example: 'newPassword123', minLength: 6 })
  @IsString()
  @MinLength(6)
  newPassword!: string;
}

export class RefreshTokenDto {
  @ApiProperty({ description: 'JWT refresh token' })
  @IsString()
  @IsNotEmpty()
  refreshToken!: string;
}
