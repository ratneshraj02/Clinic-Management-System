import { z } from 'zod';
import BaseDto from '../../../common/dto/base.dto.js';
import { appointmentStatus } from '../../../db/schema.js';

export class CreateAppointmentDto extends BaseDto {
    static schema = z.object({
        patientId: z.coerce.number().int().positive('Valid patient ID is required'),
        doctorId: z.coerce.number().int().positive('Valid doctor ID is required'),
        apptDate: z.string().datetime('Appointment date must be a valid ISO datetime'),
    });
}

export class UpdateAppointmentStatusDto extends BaseDto {
    static schema = z.object({
        status: z.enum([
            appointmentStatus.Waiting,
            appointmentStatus.InConsultation,
            appointmentStatus.Completed,
            appointmentStatus.Cancelled,
        ]),
    });
}

export class AppointmentListQueryDto extends BaseDto {
    static schema = z.object({
        doctorId: z.coerce.number().int().optional(),
        date: z.string().optional(),
    });
}
