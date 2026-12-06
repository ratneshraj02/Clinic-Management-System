import { z } from 'zod';
import BaseDto from '../../../common/dto/base.dto.js';

const prescriptionItemSchema = z.object({
    medicineName: z.string().min(1, 'Medicine name is required'),
    dosage: z.string().min(1, 'Dosage is required'),
    durationDays: z.coerce.number().int().positive('Duration days must be a positive number'),
    notes: z.string().optional().nullable(),
});

export class CreatePrescriptionDto extends BaseDto {
    static schema = z.object({
        appointmentId: z.coerce.number().int().positive('Valid appointment ID is required'),
        bp: z.string().optional().nullable(),
        weight: z.coerce.number().optional().nullable(),
        temp: z.coerce.number().optional().nullable(),
        diagnosis: z.string().min(1, 'Diagnosis is required'),
        followUpDate: z.string().datetime().optional().nullable(),
        items: z.array(prescriptionItemSchema).optional().default([]),
    });
}
