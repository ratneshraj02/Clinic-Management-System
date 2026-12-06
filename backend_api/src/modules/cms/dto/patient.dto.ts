import { z } from 'zod';
import BaseDto from '../../../common/dto/base.dto.js';

export class CreatePatientDto extends BaseDto {
    static schema = z.object({
        fullName: z.string().min(1, 'Full name is required'),
        age: z.coerce.number().int().positive('Age must be a positive number'),
        gender: z.enum(['Male', 'Female', 'Other']),
        phone: z.string().min(1, 'Phone number is required'),
        bloodGroup: z.string().optional(),
        address: z.string().optional(),
    });
}

export class PatientSearchDto extends BaseDto {
    static schema = z.object({
        search: z.string().optional(),
    });
}
