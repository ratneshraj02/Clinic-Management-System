import { and, eq, ne } from 'drizzle-orm';
import { db } from '../../../db/index.js';
import { prescriptions, appointments } from '../../../db/schema.js';
import ApiError from '../../../common/utils/api-error.js';

export interface CreatePrescriptionInput {
    appointmentId: number;
    bp?: string | null;
    weight?: number | string | null;
    temp?: number | string | null;
    diagnosis: string;
    followUpDate?: Date | string | null;
}

export interface UpdatePrescriptionInput {
    appointmentId?: number;
    bp?: string | null;
    weight?: number | string | null;
    temp?: number | string | null;
    diagnosis?: string;
    followUpDate?: Date | string | null;
}

function toDecimalString(
    val: number | string | null | undefined,
    scale: number,
): string | null {
    if (val === undefined || val === null || val === '') {
        return null;
    }
    const num = typeof val === 'number' ? val : Number(val);
    if (Number.isNaN(num)) {
        return null;
    }
    return num.toFixed(scale);
}

function toDateOnly(val: Date | string | null | undefined): Date | null {
    if (!val) {
        return null;
    }
    return val instanceof Date ? val : new Date(val);
}

export async function createPrescription(input: CreatePrescriptionInput) {
    const [appointment] = await db
        .select({ id: appointments.id })
        .from(appointments)
        .where(eq(appointments.id, input.appointmentId))
        .limit(1);

    if (!appointment) {
        throw ApiError.notFound('Appointment not found');
    }

    const [existing] = await db
        .select({ id: prescriptions.id })
        .from(prescriptions)
        .where(eq(prescriptions.appointmentId, input.appointmentId))
        .limit(1);

    if (existing) {
        throw ApiError.conflict(
            'A prescription already exists for this appointment',
        );
    }

    const [inserted] = await db
        .insert(prescriptions)
        .values({
            appointmentId: input.appointmentId,
            bp: input.bp ?? null,
            weight: toDecimalString(input.weight, 2),
            temp: toDecimalString(input.temp, 1),
            diagnosis: input.diagnosis,
            followUpDate: toDateOnly(input.followUpDate),
        })
        .$returningId();

    if (!inserted) {
        throw ApiError.internal('Failed to create prescription');
    }

    return getPrescriptionById(inserted.id);
}

export async function getPrescriptionById(prescriptionId: number) {
    const [prescription] = await db
        .select()
        .from(prescriptions)
        .where(eq(prescriptions.id, prescriptionId))
        .limit(1);

    if (!prescription) {
        throw ApiError.notFound('Prescription not found');
    }

    return prescription;
}

export async function updatePrescription(
    prescriptionId: number,
    input: UpdatePrescriptionInput,
) {
    const current = await getPrescriptionById(prescriptionId);

    const nextValues: Partial<typeof prescriptions.$inferInsert> = {};

    if (input.appointmentId !== undefined) {
        const [appointment] = await db
            .select({ id: appointments.id })
            .from(appointments)
            .where(eq(appointments.id, input.appointmentId))
            .limit(1);

        if (!appointment) {
            throw ApiError.notFound('Appointment not found');
        }

        const [duplicate] = await db
            .select({ id: prescriptions.id })
            .from(prescriptions)
            .where(
                and(
                    eq(prescriptions.appointmentId, input.appointmentId),
                    ne(prescriptions.id, prescriptionId),
                ),
            )
            .limit(1);

        if (duplicate) {
            throw ApiError.conflict(
                'Another prescription already exists for this appointment',
            );
        }

        nextValues.appointmentId = input.appointmentId;
    }

    if (input.bp !== undefined) {
        nextValues.bp = input.bp;
    }

    if (input.weight !== undefined) {
        nextValues.weight = toDecimalString(input.weight, 2);
    }

    if (input.temp !== undefined) {
        nextValues.temp = toDecimalString(input.temp, 1);
    }

    if (input.diagnosis !== undefined) {
        nextValues.diagnosis = input.diagnosis;
    }

    if (input.followUpDate !== undefined) {
        nextValues.followUpDate = toDateOnly(input.followUpDate);
    }

    if (Object.keys(nextValues).length === 0) {
        return current;
    }

    const [result] = await db
        .update(prescriptions)
        .set(nextValues)
        .where(eq(prescriptions.id, prescriptionId));

    if (result.affectedRows === 0) {
        throw ApiError.notFound('Prescription not found');
    }

    return getPrescriptionById(prescriptionId);
}

export async function deletePrescription(prescriptionId: number) {
    const [result] = await db
        .delete(prescriptions)
        .where(eq(prescriptions.id, prescriptionId));

    if (result.affectedRows === 0) {
        throw ApiError.notFound('Prescription not found');
    }
}
