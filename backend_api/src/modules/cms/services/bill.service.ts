import { eq } from 'drizzle-orm';
import { db } from '../../../db/index.js';
import { bills, appointments } from '../../../db/schema.js';
import ApiError from '../../../common/utils/api-error.js';

export type PaymentMode = 'Cash' | 'Card' | 'UPI' | 'Insurance';
export type PaymentStatus = 'Pending' | 'Paid' | 'Cancelled';

export interface CreateBillInput {
    appointmentId: number;
    consultationFee: number | string;
    extraCharges?: number | string | null;
    paymentMode: PaymentMode;
    paymentStatus?: PaymentStatus;
    billNo?: string;
}

function toMoneyString(value: number | string): string {
    const num = typeof value === 'number' ? value : Number(value);
    if (Number.isNaN(num) || num < 0) {
        throw ApiError.badRequest('Invalid monetary amount');
    }
    return num.toFixed(2);
}

function generateBillNo(): string {
    const datePart = new Date().toISOString().slice(0, 10).replace(/-/g, '');
    const randPart = Math.floor(1000 + Math.random() * 9000);
    return `BILL-${datePart}-${randPart}`;
}

export async function createBill(input: CreateBillInput) {
    const [appointment] = await db
        .select({ id: appointments.id })
        .from(appointments)
        .where(eq(appointments.id, input.appointmentId))
        .limit(1);

    if (!appointment) {
        throw ApiError.notFound('Appointment not found');
    }

    const [existing] = await db
        .select({ id: bills.id })
        .from(bills)
        .where(eq(bills.appointmentId, input.appointmentId))
        .limit(1);

    if (existing) {
        throw ApiError.conflict('A bill already exists for this appointment');
    }

    const feeNum = Number(input.consultationFee);
    const extraNum = input.extraCharges ? Number(input.extraCharges) : 0;

    if (
        Number.isNaN(feeNum) ||
        feeNum < 0 ||
        Number.isNaN(extraNum) ||
        extraNum < 0
    ) {
        throw ApiError.badRequest(
            'consultationFee and extraCharges must be non-negative numbers',
        );
    }

    const consultationFeeStr = toMoneyString(feeNum);
    const extraChargesStr = toMoneyString(extraNum);
    const totalAmountStr = toMoneyString(feeNum + extraNum);
    const billNo = input.billNo ?? generateBillNo();

    const [inserted] = await db
        .insert(bills)
        .values({
            appointmentId: input.appointmentId,
            billNo,
            consultationFee: consultationFeeStr,
            extraCharges: extraChargesStr,
            totalAmount: totalAmountStr,
            paymentMode: input.paymentMode,
            paymentStatus: input.paymentStatus ?? 'Pending',
        })
        .$returningId();

    if (!inserted) {
        throw ApiError.internal('Failed to create bill');
    }

    const [created] = await db
        .select()
        .from(bills)
        .where(eq(bills.id, inserted.id))
        .limit(1);

    return created;
}
