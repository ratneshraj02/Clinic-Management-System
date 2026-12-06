import type { Request, Response } from 'express';
import * as billService from '../services/bill.service.js';
import { db } from '../../../db/index.js';
import { bills, appointments, patients } from '../../../db/schema.js';
import { and, gte, lt, sql, eq } from 'drizzle-orm';
import { ApiError } from '../../../common/utils/api-error.js';
import ApiResponse from '../../../common/utils/api-response.js';

export async function createBill(req: Request, res: Response) {
    const {
        appointmentId,
        consultationFee,
        extraCharges,
        paymentMode,
        paymentStatus,
    } = req.body as {
        appointmentId: number;
        consultationFee: number | string;
        extraCharges?: number | string | null;
        paymentMode: string;
        paymentStatus?: string;
    };

    const bill = await billService.createBill({
        appointmentId,
        consultationFee,
        extraCharges: extraCharges ?? 0,
        paymentMode: paymentMode as any,
        paymentStatus: (paymentStatus ?? 'Pending') as any,
    });

    ApiResponse.created(res, 'Bill generated successfully', bill);
}

export async function listBills(req: Request, res: Response) {
    const { from, to } = req.query as {
        from?: string;
        to?: string;
    };

    let whereClause: any = undefined;

    if (from && to) {
        const fromDate = new Date(from);
        const toDate = new Date(to);
        toDate.setDate(toDate.getDate() + 1);

        whereClause = and(
            gte(bills.createdAt, fromDate),
            lt(bills.createdAt, toDate),
        );
    }

    const billList = await db
        .select({
            id: bills.id,
            appointmentId: bills.appointmentId,
            billNo: bills.billNo,
            consultationFee: bills.consultationFee,
            extraCharges: bills.extraCharges,
            totalAmount: bills.totalAmount,
            paymentMode: bills.paymentMode,
            paymentStatus: bills.paymentStatus,
            createdAt: bills.createdAt,
            patientCode: patients.patientCode,
            patientFullName: patients.fullName,
            patientPhone: patients.phone,
            doctorFullName: (appointments as any).doctorId,
        })
        .from(bills)
        .innerJoin(appointments, eq(bills.appointmentId, appointments.id))
        .innerJoin(patients, eq(appointments.patientId, patients.id))
        .where(whereClause)
        .orderBy(bills.createdAt);

    // Calculate aggregated revenue totals
    let totalRevenue = '0.00';
    let paidRevenue = '0.00';
    let pendingRevenue = '0.00';

    if (billList.length > 0) {
        const [revenueResult] = await db
            .select({
                totalRevenue: sql<string>`COALESCE(SUM(${bills.totalAmount}), '0.00')`,
                paidRevenue: sql<string>`COALESCE(SUM(CASE WHEN ${bills.paymentStatus} = 'Paid' THEN ${bills.totalAmount} ELSE 0 END), '0.00')`,
                pendingRevenue: sql<string>`COALESCE(SUM(CASE WHEN ${bills.paymentStatus} = 'Pending' THEN ${bills.totalAmount} ELSE 0 END), '0.00')`,
            })
            .from(bills)
            .where(whereClause);

        totalRevenue = revenueResult?.totalRevenue || '0.00';
        paidRevenue = revenueResult?.paidRevenue || '0.00';
        pendingRevenue = revenueResult?.pendingRevenue || '0.00';
    }

    ApiResponse.ok(res, 'Bills retrieved successfully', {
        bills: billList,
        summary: {
            totalRevenue,
            paidRevenue,
            pendingRevenue,
            totalCount: billList.length,
        },
    });
}
