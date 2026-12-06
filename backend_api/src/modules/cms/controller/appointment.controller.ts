import type { Request, Response } from 'express';
import * as appointmentService from '../services/appointments.service.js';
import { ApiError } from '../../../common/utils/api-error.js';
import ApiResponse from '../../../common/utils/api-response.js';
import { db } from '../../../db/index.js';
import { appointments, patients } from '../../../db/schema.js';
import { and, gte, lt, eq, max } from 'drizzle-orm';

export async function createAppointment(req: Request, res: Response) {
    const { patientId, doctorId, apptDate } = req.body as {
        patientId: number;
        doctorId: number;
        apptDate: string;
    };

    // Auto-generate sequential daily token number per doctor
    const startOfDay = new Date(apptDate);
    startOfDay.setHours(0, 0, 0, 0);
    const nextDay = new Date(startOfDay);
    nextDay.setDate(startOfDay.getDate() + 1);

    const [maxTokenRow] = await db
        .select({ maxToken: max(appointments.tokenNo) })
        .from(appointments)
        .where(
            and(
                eq(appointments.doctorId, doctorId),
                gte(appointments.apptDate, startOfDay),
                lt(appointments.apptDate, nextDay),
            ),
        );

    const nextTokenNo = (Number(maxTokenRow?.maxToken) || 0) + 1;

    const appointment = await appointmentService.createAppointment({
        patientId,
        doctorId,
        tokenNo: nextTokenNo,
        appointmentDate: apptDate,
    });

    ApiResponse.created(res, 'Appointment booked successfully', {
        ...appointment,
        tokenNo: nextTokenNo,
    });
}

export async function getAppointments(req: Request, res: Response) {
    const { doctorId, date } = req.query as {
        doctorId?: string;
        date?: string;
    };

    // Support both doctor_id (PRD) and doctorId query param styles
    const doctorIdValue = doctorId ?? (req.query as any)?.doctor_id;

    if (!doctorIdValue || !date) {
        throw ApiError.badRequest(
            'doctorId and date query parameters are required',
        );
    }

    const startOfDay = new Date(`${date}T00:00:00`);
    const nextDay = new Date(startOfDay);
    nextDay.setDate(startOfDay.getDate() + 1);

    const queue = await db
        .select({
            id: appointments.id,
            patientId: appointments.patientId,
            doctorId: appointments.doctorId,
            apptDate: appointments.apptDate,
            tokenNo: appointments.tokenNo,
            status: appointments.status,
            createdAt: appointments.createdAt,
            patientCode: patients.patientCode,
            patientFullName: patients.fullName,
            patientAge: patients.age,
            patientGender: patients.gender,
            patientPhone: patients.phone,
        })
        .from(appointments)
        .innerJoin(patients, eq(appointments.patientId, patients.id))
        .where(
            and(
                eq(appointments.doctorId, Number(doctorIdValue)),
                gte(appointments.apptDate, startOfDay),
                lt(appointments.apptDate, nextDay),
            ),
        )
        .orderBy(appointments.tokenNo);

    ApiResponse.ok(res, 'Daily appointment queue retrieved successfully', queue);
}

export async function updateAppointmentStatus(
    req: Request,
    res: Response,
) {
    const id = Number(req.params.id);
    const { status } = req.body as { status: string };

    if (!id) {
        throw ApiError.badRequest('Valid appointment ID is required');
    }

    const updated = await appointmentService.updateAppointment(id, {
        status,
    });

    ApiResponse.ok(res, 'Appointment status updated successfully', updated);
}
