import { eq } from 'drizzle-orm';
import { db } from '../../../db/index.js';
import { prescriptionItems, prescriptions } from '../../../db/schema.js';
import ApiError from '../../../common/utils/api-error.js';

export interface PrescriptionItemInput {
    medicineName: string;
    dosage: string;
    durationDays: number;
    notes?: string | null;
}

export async function addPrescriptionItems(
    prescriptionId: number,
    items: PrescriptionItemInput[],
) {
    const [prescription] = await db
        .select({ id: prescriptions.id })
        .from(prescriptions)
        .where(eq(prescriptions.id, prescriptionId))
        .limit(1);

    if (!prescription) {
        throw ApiError.notFound('Prescription not found');
    }

    if (items.length === 0) {
        return [];
    }

    await db.insert(prescriptionItems).values(
        items.map((item) => ({
            prescriptionId,
            medicineName: item.medicineName.trim(),
            dosage: item.dosage.trim(),
            durationDays: item.durationDays,
            notes: item.notes ?? null,
        })),
    );

    return getPrescriptionItems(prescriptionId);
}

export async function getPrescriptionItems(prescriptionId: number) {
    return db
        .select()
        .from(prescriptionItems)
        .where(eq(prescriptionItems.prescriptionId, prescriptionId));
}
