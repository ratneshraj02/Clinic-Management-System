import type { Request, Response, NextFunction } from 'express';
import { Router } from 'express';
import { authenticate, authorize } from '../../auth/auth.middleware.js';
import validate from '../../../common/middleware/validate.middleware.js';
import { CreatePatientDto, PatientSearchDto } from '../dto/patient.dto.js';
import {
    CreateAppointmentDto,
    UpdateAppointmentStatusDto,
    AppointmentListQueryDto,
} from '../dto/appointment.dto.js';
import { CreatePrescriptionDto } from '../dto/prescription.dto.js';
import { CreateBillDto, BillListQueryDto } from '../dto/bill.dto.js';
import * as patientController from '../controller/patient.controller.js';
import * as appointmentController from '../controller/appointment.controller.js';
import * as prescriptionController from '../controller/prescription.controller.js';
import * as billController from '../controller/bill.controller.js';

const router = Router();

// Apply authentication to all CMS routes
router.use(authenticate);

// ============ Patient Routes ============
// GET /api/patients?search=
router.get(
    '/patients',
    validate(PatientSearchDto as unknown as Parameters<typeof validate>[0]),
    (req: Request, res: Response, next: NextFunction) =>
        patientController.searchPatients(req, res).catch(next),
);

// POST /api/patients
router.post(
    '/patients',
    validate(CreatePatientDto as unknown as Parameters<typeof validate>[0]),
    authorize('Admin', 'Doctor', 'Reception'),
    (req: Request, res: Response, next: NextFunction) =>
        patientController.registerPatient(req, res).catch(next),
);

// ============ Appointment Routes ============
// GET /api/appointments?doctor_id=&date=
router.get(
    '/appointments',
    validate(
        AppointmentListQueryDto as unknown as Parameters<typeof validate>[0],
    ),
    authorize('Admin', 'Doctor', 'Reception'),
    (req: Request, res: Response, next: NextFunction) =>
        appointmentController.getAppointments(req, res).catch(next),
);

// POST /api/appointments (auto-generates token_no)
router.post(
    '/appointments',
    validate(CreateAppointmentDto as unknown as Parameters<typeof validate>[0]),
    authorize('Admin', 'Reception'),
    (req: Request, res: Response, next: NextFunction) =>
        appointmentController.createAppointment(req, res).catch(next),
);

// PATCH /api/appointments/{id}/status
router.patch(
    '/appointments/:id/status',
    validate(
        UpdateAppointmentStatusDto as unknown as Parameters<typeof validate>[0],
    ),
    authorize('Admin', 'Doctor', 'Reception'),
    (req: Request, res: Response, next: NextFunction) =>
        appointmentController.updateAppointmentStatus(req, res).catch(next),
);

// ============ Prescription Routes ============
// POST /api/prescriptions (transactional, marks appointment Completed)
router.post(
    '/prescriptions',
    validate(
        CreatePrescriptionDto as unknown as Parameters<typeof validate>[0],
    ),
    authorize('Admin', 'Doctor'),
    (req: Request, res: Response, next: NextFunction) =>
        prescriptionController.createPrescription(req, res).catch(next),
);

// GET /api/prescriptions/appointment/:appointmentId
router.get(
    '/prescriptions/appointment/:appointmentId',
    authorize('Admin', 'Doctor', 'Reception'),
    (req: Request, res: Response, next: NextFunction) =>
        prescriptionController
            .getPrescriptionByAppointment(req, res)
            .catch(next),
);

// ============ Bill Routes ============
// POST /api/bills
router.post(
    '/bills',
    validate(CreateBillDto as unknown as Parameters<typeof validate>[0]),
    authorize('Admin', 'Reception'),
    (req: Request, res: Response, next: NextFunction) =>
        billController.createBill(req, res).catch(next),
);

// GET /api/bills?from=&to=
router.get(
    '/bills',
    validate(BillListQueryDto as unknown as Parameters<typeof validate>[0]),
    authorize('Admin'),
    (req: Request, res: Response, next: NextFunction) =>
        billController.listBills(req, res).catch(next),
);

export default router;
