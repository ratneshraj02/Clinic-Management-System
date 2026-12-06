# Clinic Management System — REST API Documentation

**Base URL:** `http://localhost:4000/api`  
**Auth:** All endpoints (except `POST /api/auth/login`) require `Authorization: Bearer <JWT_TOKEN>`  
**Content-Type:** `application/json`

---

## Table of Contents

1. [Authentication](#authentication)
2. [Patients](#patients)
3. [Appointments](#appointments)
4. [Prescriptions](#prescriptions)
5. [Bills](#bills)
6. [RBAC Matrix](#rbac-matrix)
7. [Error Responses](#error-responses)
8. [Sample cURL Requests](#sample-curl-requests)

---

## Authentication

### POST `/api/auth/login`
Login with email and password. Returns a JWT token and user details.

**Request:**
```json
{
  "email": "doctor@clinic.com",
  "password": "doctor123"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 2,
      "fullName": "Dr. John Smith",
      "email": "doctor@clinic.com",
      "role": "Doctor",
      "fee": 500,
      "specialization": "General Medicine"
    }
  }
}
```

**Seed Accounts:**
| Email | Password | Role |
|-------|----------|------|
| admin@clinic.com | admin123 | Admin |
| doctor@clinic.com | doctor123 | Doctor |
| reception@clinic.com | reception123 | Reception |

---

## Patients

### POST `/api/patients`
Register a new patient. A unique `patient_code` is auto-generated (e.g., `PAT-20261205-1234`).

**Request:**
```json
{
  "fullName": "Alice Patient",
  "age": 30,
  "gender": "Female",
  "phone": "+1234567890",
  "bloodGroup": "O+",
  "address": "123 Main St"
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Patient registered successfully",
  "data": {
    "id": 1,
    "patientCode": "PAT-20261205-5539",
    "fullName": "Alice Patient",
    "age": 30,
    "gender": "Female",
    "phone": "+1234567890",
    "bloodGroup": "O+",
    "address": "123 Main St",
    "createdAt": "2026-12-05T11:28:28.000Z"
  }
}
```

### GET `/api/patients?search=`
Search patients by phone number, name, or patient code.

**Query Params:**
- `search` (optional): Search term

**Response (200):**
```json
{
  "success": true,
  "message": "Patients retrieved successfully",
  "data": [
    {
      "id": 1,
      "patientCode": "PAT-20261205-5539",
      "fullName": "Alice Patient",
      "age": 30,
      "gender": "Female",
      "phone": "+1234567890",
      "bloodGroup": "O+",
      "address": "123 Main St",
      "createdAt": "2026-12-05T11:28:28.000Z"
    }
  ]
}
```

---

## Appointments

### POST `/api/appointments`
Book a new appointment. The `token_no` is auto-generated sequentially per doctor per day.

**Request:**
```json
{
  "patientId": 1,
  "doctorId": 2,
  "apptDate": "2026-12-05T10:00:00.000Z"
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Appointment booked successfully",
  "data": {
    "id": 1,
    "patientId": 1,
    "doctorId": 2,
    "apptDate": "2026-12-05T10:00:00.000Z",
    "tokenNo": 1,
    "status": "Waiting",
    "createdAt": "2026-12-05T11:28:28.000Z"
  }
}
```

### GET `/api/appointments?doctor_id=&date=`
Get the daily appointment queue for a specific doctor, ordered by token number.

**Query Params:**
- `doctor_id` (required): Doctor's user ID
- `date` (required): Date in `YYYY-MM-DD` format

**Response (200):**
```json
{
  "success": true,
  "message": "Daily appointment queue retrieved successfully",
  "data": [
    {
      "id": 1,
      "patientId": 1,
      "doctorId": 2,
      "apptDate": "2026-12-05T10:00:00.000Z",
      "tokenNo": 1,
      "status": "Waiting",
      "patientCode": "PAT-20261205-5539",
      "patientFullName": "Alice Patient",
      "patientAge": 30,
      "patientGender": "Female",
      "patientPhone": "+1234567890"
    },
    {
      "id": 2,
      "patientId": 2,
      "doctorId": 2,
      "apptDate": "2026-12-05T11:00:00.000Z",
      "tokenNo": 2,
      "status": "Waiting",
      ...
    }
  ]
}
```

### PATCH `/api/appointments/{id}/status`
Update the queue status of an appointment.

**Status flow:** `Waiting` → `In Consultation` → `Completed` / `Cancelled`

**Request:**
```json
{
  "status": "In Consultation"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Appointment status updated successfully",
  "data": {
    "id": 1,
    "patientId": 1,
    "doctorId": 2,
    "apptDate": "2026-12-05T10:00:00.000Z",
    "tokenNo": 1,
    "status": "In Consultation",
    "createdAt": "2026-12-05T11:28:28.000Z"
  }
}
```

---

## Prescriptions

### POST `/api/prescriptions`
Create a prescription for a completed consultation. This is a **transactional** operation that:
1. Inserts into `prescriptions`
2. Inserts prescription items into `prescription_items`
3. Marks the appointment status as `Completed`

**Request:**
```json
{
  "appointmentId": 1,
  "bp": "120/80",
  "weight": 70.5,
  "temp": 98.6,
  "diagnosis": "Common cold",
  "followUpDate": "2026-12-12T00:00:00.000Z",
  "items": [
    {
      "medicineName": "Paracetamol",
      "dosage": "1-0-1",
      "durationDays": 5,
      "notes": "After meals"
    },
    {
      "medicineName": "Cetirizine",
      "dosage": "0-0-1",
      "durationDays": 3,
      "notes": "Before bed"
    }
  ]
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Prescription created successfully",
  "data": {
    "prescriptionId": 1,
    "appointmentId": 1,
    "status": "Completed"
  }
}
```

### GET `/api/prescriptions/appointment/:appointmentId`
Get the prescription and its medicine items for a specific appointment.

**Response (200):**
```json
{
  "success": true,
  "message": "Prescription retrieved successfully",
  "data": {
    "id": 1,
    "appointmentId": 1,
    "bp": "120/80",
    "weight": "70.50",
    "temp": "98.6",
    "diagnosis": "Common cold",
    "followUpDate": "2026-12-12",
    "createdAt": "2026-12-05T11:28:28.000Z",
    "items": [
      {
        "id": 1,
        "prescriptionId": 1,
        "medicineName": "Paracetamol",
        "dosage": "1-0-1",
        "durationDays": 5,
        "notes": "After meals"
      },
      {
        "id": 2,
        "prescriptionId": 1,
        "medicineName": "Cetirizine",
        "dosage": "0-0-1",
        "durationDays": 3,
        "notes": "Before bed"
      }
    ]
  }
}
```

---

## Bills

### POST `/api/bills`
Generate an itemized bill linked to an appointment. Auto-generates a unique `bill_no` and calculates `total_amount`.

**Request:**
```json
{
  "appointmentId": 1,
  "consultationFee": 500,
  "extraCharges": 50,
  "paymentMode": "Cash",
  "paymentStatus": "Paid"
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Bill generated successfully",
  "data": {
    "id": 1,
    "appointmentId": 1,
    "billNo": "BILL-20261205-4014",
    "consultationFee": "500.00",
    "extraCharges": "50.00",
    "totalAmount": "550.00",
    "paymentMode": "Cash",
    "paymentStatus": "Paid",
    "createdAt": "2026-12-05T11:28:28.000Z"
  }
}
```

### GET `/api/bills?from=&to=`
Get itemized bills within a date range with aggregated revenue totals.

**Query Params:**
- `from` (optional): Start date (ISO datetime)
- `to` (optional): End date (ISO datetime)

**Response (200):**
```json
{
  "success": true,
  "message": "Bills retrieved successfully",
  "data": {
    "bills": [
      {
        "id": 1,
        "appointmentId": 1,
        "billNo": "BILL-20261205-4014",
        "consultationFee": "500.00",
        "extraCharges": "50.00",
        "totalAmount": "550.00",
        "paymentMode": "Cash",
        "paymentStatus": "Paid",
        "createdAt": "2026-12-05T11:28:28.000Z",
        "appointment": {
          "patient": {
            "id": 1,
            "patientCode": "PAT-20261205-5539",
            "fullName": "Alice Patient",
            "phone": "+1234567890"
          },
          "doctor": {
            "id": 2,
            "fullName": "Dr. John Smith",
            "specialization": "General Medicine",
            "fee": 500
          }
        }
      }
    ],
    "summary": {
      "totalRevenue": "550.00",
      "paidRevenue": "550.00",
      "pendingRevenue": "0.00",
      "totalCount": 1
    }
  }
}
```

---

## RBAC Matrix

| Endpoint | Method | Admin | Doctor | Reception |
|----------|--------|-------|--------|-----------|
| `/api/auth/login` | POST | ✅ | ✅ | ✅ |
| `/api/patients` | GET | ✅ | ✅ | ✅ |
| `/api/patients` | POST | ✅ | ✅ | ✅ |
| `/api/appointments` | GET | ✅ | ✅ | ✅ |
| `/api/appointments` | POST | ✅ | ❌ | ✅ |
| `/api/appointments/:id/status` | PATCH | ✅ | ✅ | ✅ |
| `/api/prescriptions` | POST | ✅ | ✅ | ❌ |
| `/api/prescriptions/appointment/:id` | GET | ✅ | ✅ | ✅ |
| `/api/bills` | POST | ✅ | ❌ | ✅ |
| `/api/bills` | GET | ✅ | ❌ | ❌ |

---

## Error Responses

All errors follow this format:

```json
{
  "success": false,
  "message": "Error description"
}
```

| Status Code | Meaning |
|-------------|---------|
| 400 | Bad Request (validation error) |
| 401 | Unauthorized (missing/invalid token) |
| 403 | Forbidden (insufficient role) |
| 404 | Not Found |
| 409 | Conflict (e.g., duplicate email, existing prescription) |
| 500 | Internal Server Error |

---

## Sample cURL Requests

### 1. Login as Doctor
```bash
curl -X POST http://localhost:4000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"doctor@clinic.com","password":"doctor123"}'
```

### 2. Register a Patient
```bash
curl -X POST http://localhost:4000/api/patients \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -d '{"fullName":"Alice Patient","age":30,"gender":"Female","phone":"+1234567890","bloodGroup":"O+","address":"123 Main St"}'
```

### 3. Book an Appointment
```bash
curl -X POST http://localhost:4000/api/appointments \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -d '{"patientId":1,"doctorId":2,"apptDate":"2026-12-05T10:00:00.000Z"}'
```

### 4. Get Doctor's Daily Queue
```bash
curl -X GET "http://localhost:4000/api/appointments?doctor_id=2&date=2026-12-05" \
  -H "Authorization: Bearer <JWT_TOKEN>"
```

### 5. Update Appointment Status
```bash
curl -X PATCH http://localhost:4000/api/appointments/1/status \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -d '{"status":"In Consultation"}'
```

### 6. Create a Prescription
```bash
curl -X POST http://localhost:4000/api/prescriptions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -d '{"appointmentId":1,"bp":"120/80","weight":70.5,"temp":98.6,"diagnosis":"Common cold","followUpDate":"2026-12-12T00:00:00.000Z","items":[{"medicineName":"Paracetamol","dosage":"1-0-1","durationDays":5,"notes":"After meals"}]}'
```

### 7. Get Prescription for an Appointment
```bash
curl -X GET http://localhost:4000/api/prescriptions/appointment/1 \
  -H "Authorization: Bearer <JWT_TOKEN>"
```

### 8. Generate a Bill
```bash
curl -X POST http://localhost:4000/api/bills \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <JWT_TOKEN>" \
  -d '{"appointmentId":1,"consultationFee":500,"extraCharges":50,"paymentMode":"Cash","paymentStatus":"Paid"}'
```

### 9. List Bills with Revenue (Admin only)
```bash
curl -X GET "http://localhost:4000/api/bills?from=2026-12-01T00:00:00.000Z&to=2026-12-31T23:59:59.999Z" \
  -H "Authorization: Bearer <JWT_TOKEN>"
```

---

## Database Schema (6 Tables)

| Table | Description |
|-------|-------------|
| `users` | Staff accounts (Admin, Doctor, Reception) |
| `patients` | Patient profiles with unique `patient_code` |
| `appointments` | Appointments with auto `token_no` and queue status |
| `prescriptions` | Vitals, diagnosis, follow-up date per appointment |
| `prescription_items` | Medicines prescribed (dosage, duration, notes) |
| `bills` | Itemized bills with `bill_no`, fees, payment tracking |

---

## Setup & Run

```bash
# 1. Start MySQL (Docker)
docker compose up -d

# 2. Load schema + seed data
docker exec -i Clinic-Management-System mysql -u app_user -padmin123 app_db < database/clinic_schema.sql

# 3. Configure environment
cp .env.example .env

# 4. Build and start
npm run build
npm start
```

**Server:** `http://localhost:4000`
