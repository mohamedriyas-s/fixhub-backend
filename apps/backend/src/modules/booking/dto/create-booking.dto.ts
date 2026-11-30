import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsArray,
  IsDateString,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  ValidateNested,
} from 'class-validator';

export class CreateBookingDto {
  @ApiProperty({ example: 'sub-service-uuid' })
  @IsUUID()
  subServiceId!: string;

  @ApiProperty({ example: 'address-uuid' })
  @IsUUID()
  addressId!: string;

  @ApiProperty({ example: '2026-07-20' })
  @IsDateString()
  scheduledDate!: string;

  @ApiProperty({ example: '10:00-12:00' })
  @Matches(/^([01]\d|2[0-3]):[0-5]\d-([01]\d|2[0-3]):[0-5]\d$/)
  scheduledSlot!: string;

  @ApiPropertyOptional({ example: 'Fan is noisy and speed is inconsistent.' })
  @IsOptional()
  @IsString()
  @MaxLength(1000)
  description?: string;

  @ApiPropertyOptional({ example: ['Noisy fan', 'Slow speed'], type: [String] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  issueTags?: string[];

  @ApiPropertyOptional({ example: '9876543210' })
  @IsOptional()
  @IsString()
  @Matches(/^[6-9]\d{9}$/, { message: 'Contact number must be a valid 10-digit mobile number' })
  contactNumber?: string;
}

export class BookingSummaryDto extends CreateBookingDto {}

export class ConfirmBookingDto {
  @ApiPropertyOptional({ type: CreateBookingDto })
  @IsOptional()
  @ValidateNested()
  @Type(() => CreateBookingDto)
  booking?: CreateBookingDto;
}

export class AvailableSlotsQueryDto {
  @ApiProperty({ example: 'sub-service-uuid' })
  @IsUUID()
  subServiceId!: string;

  @ApiProperty({ example: '600099' })
  @IsString()
  @MaxLength(10)
  pincode!: string;

  @ApiProperty({ example: '2026-07-20' })
  @IsDateString()
  date!: string;
}

export class CheckTechniciansQueryDto {
  @ApiProperty({ example: 'sub-service-uuid' })
  @IsUUID()
  subServiceId!: string;

  @ApiProperty({ example: '600099' })
  @IsString()
  @MaxLength(10)
  pincode!: string;
}
