import type { Request, Response } from 'express';
import * as patientService from '../services/patient.service.js';
import { ApiError } from '../../../common/utils/api-error.js';
import ApiResponse from '../../../common/utils/api-response.js';

export async function registerPatient(req: Request, res: Response) {
    const patient = await patientService.createPatient(req.body as {
        patientCode: string;
        fullName: string;
        age: number;
        gender: 'Male' | 'Female' | 'Other';
        phone: string;
        bloodGroup: string;
        address: string;
    });
    ApiResponse.created(res, 'Patient registered successfully', patient);
}

export async function searchPatients(req: Request, res: Response) {
    const { search } = req.query as { search?: string };
    const patients = await patientService.listPatients(search);
    ApiResponse.ok(res, 'Patients retrieved successfully', patients);
}

export async function getPatientById(req: Request, res: Response) {
    const id = Number(req.params.id);
    if (!id) {
        throw ApiError.badRequest('Valid patient ID is required');
    }
    const patient = await patientService.getPatientById(id);
    ApiResponse.ok(res, 'Patient retrieved successfully', patient);
}
