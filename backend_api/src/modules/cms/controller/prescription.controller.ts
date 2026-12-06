import type { Request, Response } from 'express';
import { ApiError } from '../../../common/utils/api-error.js';
import ApiResponse from '../../../common/utils/api-response.js';
import { db } from '../../../db/index.js';
import {
    prescriptions,
    appointments,
    prescriptionItems,
} from '../../../db/schema.js';
import { eq } from 'drizzle-orm';

export async function createPrescription(req: Request, res: Response) {
    const {
        appointmentId,
        bp,
        weight,
        temp,
        diagnosis,
        followUpDate,
        items,
    } = req.body as {
        appointmentId: number;
        bp?: string | null;
        weight?: number | string | null;
        temp?: number | string | null;
        diagnosis: string;
        followUpDate?: string | null;
        items?: Array<{
            medicineName: string;
            dosage: string;
            durationDays: number;
            notes?: string | null;
        }>;
    };

    const prescriptionId = await db.transaction(async (tx) => {
        const [rxResult] = await tx.insert(prescriptions).values({
            appointmentId,
            bp,
            weight: weight ? String(weight) : null,
            temp: temp ? String(temp) : null,
            diagnosis,
            followUpDate: followUpDate ? new Date(followUpDate) : null,
        });

        const newPrescriptionId = rxResult.insertId;

        if (Array.isArray(items) && items.length > 0) {
            await tx.insert(prescriptionItems).values(
                items.map((item: any) => ({
                    prescriptionId: newPrescriptionId,
                    medicineName: item.medicineName,
                    dosage: item.dosage,
                    durationDays: Number(item.durationDays),
                    notes: item.notes || null,
                })),
            );
        }

        await tx
            .update(appointments)
            .set({ status: 'Completed' })
            .where(eq(appointments.id, appointmentId));

        return newPrescriptionId;
    });

    ApiResponse.created(res, 'Prescription created successfully', {
        prescriptionId,
        appointmentId,
        status: 'Completed',
    });
}

export async function getPrescriptionByAppointment(
    req: Request,
    res: Response,
) {
    const appointmentId = Number(req.params.appointmentId);

    const [prescription] = await db
        .select()
        .from(prescriptions)
        .where(eq(prescriptions.appointmentId, appointmentId))
        .limit(1);

    if (!prescription) {
        throw ApiError.notFound(
            'Prescription not found for this appointment',
        );
    }

    const items = await db
        .select()
        .from(prescriptionItems)
        .where(
            eq(prescriptionItems.prescriptionId, prescription.id),
        );

    ApiResponse.ok(res, 'Prescription retrieved successfully', {
        ...prescription,
        items,
    });
}
