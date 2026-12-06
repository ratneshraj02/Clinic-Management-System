import { db } from '../../../db/index.js';
import { appointments, patients, users, appointmentStatus } from '../../../db/schema.js';
import { eq } from 'drizzle-orm';
import ApiError from '../../../common/utils/api-error.js';

export async function createAppointment({
    patientId,
    doctorId,
    tokenNo,
    appointmentDate,
}: {
    patientId: number;
    doctorId: number;
    tokenNo: number;
    appointmentDate: string; // YYYY-MM-DD
}) {
    // Validate patient exists
    const [patient] = await db
        .select({ id: patients.id })
        .from(patients)
        .where(eq(patients.id, patientId))
        .limit(1);

    if (!patient) {
        throw ApiError.notFound(`Patient with ID ${patientId} not found`);
    }

    // Validate doctor exists and is a Doctor role
    const [doctor] = await db
        .select({ id: users.id, role: users.role })
        .from(users)
        .where(eq(users.id, doctorId))
        .limit(1);

    if (!doctor) {
        throw ApiError.notFound(`Doctor with ID ${doctorId} not found`);
    }

    if (doctor.role !== 'Doctor') {
        throw ApiError.badRequest(`User with ID ${doctorId} is not a doctor`);
    }

    const [result] = await db.insert(appointments).values({
        patientId,
        doctorId,
        tokenNo,
        apptDate: new Date(appointmentDate),
        status: appointmentStatus.Waiting,
    });

    const [appointment] = await db
        .select()
        .from(appointments)
        .where(eq(appointments.id, result.insertId))
        .limit(1);

    return appointment;
}

export async function getAppointmentById(appointmentId: number) {
    const [appointment] = await db
        .select()
        .from(appointments)
        .where(eq(appointments.id, appointmentId))
        .limit(1);

    if (!appointment) {
        throw new Error('Appointment not found');
    }

    return appointment;
}

export async function updateAppointment(
    appointmentId: number,
    {
        patientId,
        doctorId,
        tokenNo,
        appointmentDate,
        status,
    }: {
        patientId?: number;
        doctorId?: number;
        tokenNo?: number;
        appointmentDate?: string;
        status?:
            | typeof appointmentStatus.Waiting
            | typeof appointmentStatus.InConsultation
            | typeof appointmentStatus.Completed
            | typeof appointmentStatus.Cancelled;
    },
) {
    const setValues: Record<string, unknown> = {};

    if (patientId !== undefined) setValues.patientId = patientId;
    if (doctorId !== undefined) setValues.doctorId = doctorId;
    if (tokenNo !== undefined) setValues.tokenNo = tokenNo;
    if (appointmentDate !== undefined)
        setValues.apptDate = new Date(appointmentDate);
    if (status !== undefined) setValues.status = status;

    const [updated] = await db
        .update(appointments)
        .set(setValues)
        .where(eq(appointments.id, appointmentId));

    if (!updated) {
        throw new Error('Appointment not found or not updated');
    }

    const [appointment] = await db
        .select()
        .from(appointments)
        .where(eq(appointments.id, appointmentId))
        .limit(1);

    return appointment;
}

export async function deleteAppointment(appointmentId: number) {
    const [result] = await db
        .delete(appointments)
        .where(eq(appointments.id, appointmentId));

    if (result.affectedRows === 0) {
        throw new Error('Appointment not found or not deleted');
    }

    return { message: 'Appointment deleted successfully' };
}
