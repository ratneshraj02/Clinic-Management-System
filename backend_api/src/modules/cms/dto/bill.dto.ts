import { z } from 'zod';
import BaseDto from '../../../common/dto/base.dto.js';
import { paymentMode, paymentStatus } from '../../../db/schema.js';

export class CreateBillDto extends BaseDto {
    static schema = z.object({
        appointmentId: z.coerce.number().int().positive('Valid appointment ID is required'),
        consultationFee: z.coerce.number().nonnegative('Consultation fee must be non-negative'),
        extraCharges: z.coerce.number().nonnegative('Extra charges must be non-negative').optional().default(0),
        paymentMode: z.enum([paymentMode.Cash, paymentMode.Card, paymentMode.UPI, paymentMode.Insurance]),
        paymentStatus: z.enum([paymentStatus.Pending, paymentStatus.Paid, paymentStatus.Cancelled]).optional().default(paymentStatus.Pending),
    });
}

export class BillListQueryDto extends BaseDto {
    static schema = z.object({
        from: z.string().datetime().optional(),
        to: z.string().datetime().optional(),
    });
}
