import {
    mysqlTable,
    serial,
    varchar,
    mysqlEnum,
    decimal,
    int,
    text,
    date,
    datetime,
    timestamp,
} from 'drizzle-orm/mysql-core';

//user role
export const userRole = {
    Admin: 'Admin',
    Doctor: 'Doctor',
    Reception: 'Reception',
};

export const gender = {
    Male: 'Male',
    Female: 'Female',
    Other: 'Other',
};

export const appointmentStatus = {
    Waiting: 'Waiting',
    InConsultation: 'In Consultation',
    Completed: 'Completed',
    Cancelled: 'Cancelled',
};

export const paymentMode = {
    Cash: 'Cash',
    Card: 'Card',
    UPI: 'UPI',
    Insurance: 'Insurance',
};

export const paymentStatus = {
    Pending: 'Pending',
    Paid: 'Paid',
    Cancelled: 'Cancelled',
};

// 1. Users (Admin, Doctor, Reception)
export const users = mysqlTable('users', {
    id: serial('id').primaryKey(),
    fullName: varchar('full_name', { length: 150 }).notNull(),
    role: mysqlEnum('role', [
        userRole.Admin,
        userRole.Doctor,
        userRole.Reception,
    ]).notNull(),
    specialization: varchar('specialization', { length: 100 }),
    fee: decimal('fee', { precision: 10, scale: 2 }),
    email: varchar('email', { length: 255 }).notNull().unique(),
    passwordHash: varchar('password_hash', { length: 255 }).notNull(),
    createdAt: timestamp('created_at').defaultNow().notNull(),
});

// 2. Patients
export const patients = mysqlTable('patients', {
    id: serial('id').primaryKey(),
    patientCode: varchar('patient_code', { length: 50 }).notNull().unique(),
    fullName: varchar('full_name', { length: 150 }).notNull(),
    age: int('age').notNull(),
    gender: mysqlEnum('gender', [gender.Male, gender.Female, gender.Other]).notNull(),
    phone: varchar('phone', { length: 20 }).notNull(),
    bloodGroup: varchar('blood_group', { length: 10 }),
    address: text('address'),
    createdAt: timestamp('created_at').defaultNow().notNull(),
});

// 3. Appointments
export const appointments = mysqlTable('appointments', {
    id: serial('id').primaryKey(),
    patientId: int('patient_id')
        .notNull()
        .references(() => patients.id, { onDelete: 'cascade' }),
    doctorId: int('doctor_id')
        .notNull()
        .references(() => users.id, { onDelete: 'restrict' }),
    apptDate: datetime('appt_date').notNull(),
    tokenNo: int('token_no').notNull(),
    status: mysqlEnum('status', [
        appointmentStatus.Waiting,
        appointmentStatus.InConsultation,
        appointmentStatus.Completed,
        appointmentStatus.Cancelled,
    ])
        .default(appointmentStatus.Waiting)
        .notNull(),
    createdAt: timestamp('created_at').defaultNow().notNull(),
});

// 4. Prescriptions
export const prescriptions = mysqlTable('prescriptions', {
    id: serial('id').primaryKey(),
    appointmentId: int('appointment_id')
        .notNull()
        .unique() // 1-to-1 with appointment
        .references(() => appointments.id, { onDelete: 'cascade' }),
    bp: varchar('bp', { length: 20 }),
    weight: decimal('weight', { precision: 5, scale: 2 }),
    temp: decimal('temp', { precision: 4, scale: 1 }),
    diagnosis: text('diagnosis').notNull(),
    followUpDate: date('follow_up_date'),
    createdAt: timestamp('created_at').defaultNow().notNull(),
});

// 5. Prescription Items
export const prescriptionItems = mysqlTable('prescription_items', {
    id: serial('id').primaryKey(),
    prescriptionId: int('prescription_id')
        .notNull()
        .references(() => prescriptions.id, { onDelete: 'cascade' }),
    medicineName: varchar('medicine_name', { length: 150 }).notNull(),
    dosage: varchar('dosage', { length: 100 }).notNull(),
    durationDays: int('duration_days').notNull(),
    notes: text('notes'),
});

// 6. Bills
export const bills = mysqlTable('bills', {
    id: serial('id').primaryKey(),
    appointmentId: int('appointment_id')
        .notNull()
        .unique() // 1-to-1 with appointment
        .references(() => appointments.id, { onDelete: 'cascade' }),
    billNo: varchar('bill_no', { length: 50 }).notNull().unique(),
    consultationFee: decimal('consultation_fee', {
        precision: 10,
        scale: 2,
    }).notNull(),
    extraCharges: decimal('extra_charges', { precision: 10, scale: 2 })
        .default('0.00')
        .notNull(),
    totalAmount: decimal('total_amount', { precision: 10, scale: 2 }).notNull(),
    paymentMode: mysqlEnum('payment_mode', [
        paymentMode.Cash,
        paymentMode.Card,
        paymentMode.UPI,
        paymentMode.Insurance,
    ]).notNull(),
    paymentStatus: mysqlEnum('payment_status', [
        paymentStatus.Pending,
        paymentStatus.Paid,
        paymentStatus.Cancelled
    ])
        .default(paymentStatus.Pending)
        .notNull(),
    createdAt: timestamp('created_at').defaultNow().notNull(),
});
