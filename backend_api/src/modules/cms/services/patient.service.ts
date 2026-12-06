import { db } from '../../../db/index.js';
import { patients } from '../../../db/schema.js';
import { eq, or, like } from 'drizzle-orm';

function generatePatientCode(): string {
    const datePart = new Date().toISOString().slice(0, 10).replace(/-/g, '');
    const randPart = Math.floor(1000 + Math.random() * 9000);
    return `PAT-${datePart}-${randPart}`;
}

export async function createPatient({
    fullName,
    age,
    gender,
    phone,
    bloodGroup,
    address,
}: {
    fullName: string;
    age: number;
    gender: 'Male' | 'Female' | 'Other';
    phone: string;
    bloodGroup: string;
    address: string;
}) {
    const patientCode = generatePatientCode();

    const [result] = await db.insert(patients).values({
        patientCode,
        fullName,
        age,
        gender,
        phone,
        bloodGroup,
        address,
    });

    return getPatientById(result.insertId);
}

export async function getPatientById(id: number) {
    const [patient] = await db
        .select()
        .from(patients)
        .where(eq(patients.id, id))
        .limit(1);

    if (!patient) {
        throw new Error('Patient not found');
    }

    return patient;
}

export async function getPatientByCode(patientCode: string) {
    const [patient] = await db
        .select()
        .from(patients)
        .where(eq(patients.patientCode, patientCode))
        .limit(1);

    if (!patient) {
        throw new Error('Patient not found');
    }

    return patient;
}

export async function updatePatient(
    id: number,
    {
        fullName,
        age,
        gender,
        phone,
        bloodGroup,
        address,
    }: {
        fullName?: string;
        age?: number;
        gender?: 'Male' | 'Female' | 'Other';
        phone?: string;
        bloodGroup?: string;
        address?: string;
    },
) {
    await db
        .update(patients)
        .set({
            fullName,
            age,
            gender,
            phone,
            bloodGroup,
            address,
        })
        .where(eq(patients.id, id));

    return getPatientById(id);
}

export async function deletePatient(id: number) {
    const [patient] = await db
        .select()
        .from(patients)
        .where(eq(patients.id, id))
        .limit(1);

    if (!patient) {
        throw new Error('Patient not found');
    }

    await db.delete(patients).where(eq(patients.id, id));

    return patient;
}

export async function listPatients(search?: string) {
    const searchTerm = search ? `%${search}%` : null;

    const patientsList = await db
        .select()
        .from(patients)
        .where(
            searchTerm
                ? or(
                    like(patients.fullName, searchTerm),
                    like(patients.phone, searchTerm),
                    like(patients.patientCode, searchTerm),
                )
                : undefined,
        );

    return patientsList;
}
