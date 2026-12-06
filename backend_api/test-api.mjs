import { createApplication } from './dist/app/index.js';
import http from 'node:http';

const app = createApplication();
const server = http.createServer(app);

server.listen(4000, '127.0.0.1', () => {
    console.log('Test server listening on 127.0.0.1:4000');
    runTests();
});

async function fetchReq(method, path, body, token) {
    const headers = {
        'Content-Type': 'application/json',
    };
    if (token) headers['Authorization'] = `Bearer ${token}`;
    const opts = { method, headers };
    if (body) opts.body = JSON.stringify(body);
    const res = await fetch('http://127.0.0.1:4000' + path, opts);
    const text = await res.text();
    let json;
    try { json = JSON.parse(text); } catch { json = text; }
    return { status: res.status, body: json };
}

async function runTests() {
    let passed = 0, failed = 0;
    function check(name, cond) {
        if (cond) { passed++; console.log('PASS:', name); }
        else { failed++; console.log('FAIL:', name); }
    }

    try {
        // 1. Login Doctor
        console.log('\n--- LOGIN Doctor ---');
        let r = await fetchReq('POST', '/api/auth/login', { email: 'doctor@clinic.com', password: 'doctor123' });
        console.log('Status:', r.status, JSON.stringify(r.body).slice(0, 200));
        check('Doctor login returns 200', r.status === 200);
        check('Doctor login returns token', r.body.data && !!r.body.data.token);
        check('Doctor login returns user role', r.body.data && r.body.data.user && r.body.data.user.role === 'Doctor');
        const doctorToken = r.body.data.token;

        // 2. Login Receptionist
        console.log('\n--- LOGIN Receptionist ---');
        r = await fetchReq('POST', '/api/auth/login', { email: 'reception@clinic.com', password: 'reception123' });
        console.log('Status:', r.status);
        check('Reception login returns 200', r.status === 200);
        check('Reception login returns token', r.body.data && !!r.body.data.token);
        const receptionToken = r.body.data.token;

        // 3. Login Admin
        console.log('\n--- LOGIN Admin ---');
        r = await fetchReq('POST', '/api/auth/login', { email: 'admin@clinic.com', password: 'admin123' });
        console.log('Status:', r.status);
        check('Admin login returns 200', r.status === 200);
        check('Admin login returns token', r.body.data && !!r.body.data.token);
        const adminToken = r.body.data.token;

        // 4. Register Patient (Receptionist)
        console.log('\n--- REGISTER Patient ---');
        r = await fetchReq('POST', '/api/patients', {
            fullName: 'Alice Patient',
            age: 30,
            gender: 'Female',
            phone: '+1234567890',
            bloodGroup: 'O+',
            address: '123 Main St'
        }, receptionToken);
        console.log('Status:', r.status, JSON.stringify(r.body).slice(0, 300));
        check('Register patient returns 201', r.status === 201);
        check('Patient has patient_code', !!r.body.data?.patientCode);
        const patientId = r.body.data?.id;

        // 5. Search Patients
        console.log('\n--- SEARCH Patients ---');
        r = await fetchReq('GET', '/api/patients?search=Alice', null, receptionToken);
        console.log('Status:', r.status);
        check('Search patients returns 200', r.status === 200);
        check('Search returns patient', Array.isArray(r.body.data) && r.body.data.length > 0);

        // 6. Book Appointment (Receptionist)
        console.log('\n--- BOOK Appointment ---');
        r = await fetchReq('POST', '/api/appointments', {
            patientId,
            doctorId: 2,
            apptDate: '2026-12-05T10:00:00.000Z'
        }, receptionToken);
        console.log('Status:', r.status, JSON.stringify(r.body).slice(0, 300));
        check('Book appointment returns 201', r.status === 201);
        check('Appointment has token_no', r.body.data && r.body.data.tokenNo >= 1);
        const apptId = r.body.data?.id;

        // 7. Book second appointment (token should be #02)
        console.log('\n--- BOOK 2nd Appointment (token #02) ---');
        r = await fetchReq('POST', '/api/patients', {
            fullName: 'Bob Patient',
            age: 25,
            gender: 'Male',
            phone: '+1234567891',
            address: '456 Oak Ave'
        }, receptionToken);
        const patientId2 = r.body.data.id;
        r = await fetchReq('POST', '/api/appointments', {
            patientId: patientId2,
            doctorId: 2,
            apptDate: '2026-12-05T11:00:00.000Z'
        }, receptionToken);
        console.log('Status:', r.status);
        check('2nd appointment token_no > first', r.body.data && r.body.data.tokenNo >= 2);

        // 8. Get Doctor Queue (Doctor)
        console.log('\n--- GET Doctor Queue ---');
        r = await fetchReq('GET', '/api/appointments?doctor_id=2&date=2026-12-05', null, doctorToken);
        console.log('Status:', r.status, JSON.stringify(r.body).slice(0, 400));
        check('Get queue returns 200', r.status === 200);
        check('Queue has 2+ appointments', Array.isArray(r.body.data) && r.body.data.length >= 2);

        // 9. Update Appointment Status to In Consultation (Doctor)
        console.log('\n--- UPDATE Status to In Consultation ---');
        r = await fetchReq('PATCH', `/api/appointments/${apptId}/status`, { status: 'In Consultation' }, doctorToken);
        console.log('Status:', r.status, JSON.stringify(r.body));
        check('Status update returns 200', r.status === 200);
        check('Status is In Consultation', r.body.data && r.body.data.status === 'In Consultation');

        // 10. Create Prescription (Doctor)
        console.log('\n--- CREATE Prescription ---');
        r = await fetchReq('POST', '/api/prescriptions', {
            appointmentId: apptId,
            bp: '120/80',
            weight: 70.5,
            temp: 98.6,
            diagnosis: 'Common cold',
            followUpDate: '2026-12-12T00:00:00.000Z',
            items: [
                { medicineName: 'Paracetamol', dosage: '1-0-1', durationDays: 5, notes: 'After meals' },
                { medicineName: 'Cetirizine', dosage: '0-0-1', durationDays: 3, notes: 'Before bed' }
            ]
        }, doctorToken);
        console.log('Status:', r.status, JSON.stringify(r.body).slice(0, 300));
        check('Create prescription returns 201', r.status === 201);
        check('Prescription marks appointment Completed', r.body.data && r.body.data.status === 'Completed');

        // 11. Get Prescription by Appointment
        console.log('\n--- GET Prescription ---');
        r = await fetchReq('GET', `/api/prescriptions/appointment/${apptId}`, null, doctorToken);
        console.log('Status:', r.status);
        check('Get prescription returns 200', r.status === 200);
        check('Prescription has items', r.body.data && Array.isArray(r.body.data.items) && r.body.data.items.length === 2);

        // 12. Create Bill (Receptionist)
        console.log('\n--- CREATE Bill ---');
        r = await fetchReq('POST', '/api/bills', {
            appointmentId: apptId,
            consultationFee: 500,
            extraCharges: 50,
            paymentMode: 'Cash',
            paymentStatus: 'Paid'
        }, receptionToken);
        console.log('Status:', r.status, JSON.stringify(r.body).slice(0, 300));
        check('Create bill returns 201', r.status === 201);
        check('Bill has bill_no', !!r.body.data?.billNo);
        check('Bill total is 550', r.body.data && Number(r.body.data.totalAmount) === 550);

        // 13. List Bills with Revenue (Admin)
        console.log('\n--- LIST Bills (Admin) ---');
        r = await fetchReq('GET', '/api/bills?from=2026-12-01&to=2026-12-31', null, adminToken);
        console.log('Status:', r.status);
        check('List bills returns 200', r.status === 200);
        check('Bills has summary', r.body.data && r.body.data.summary);
        if (r.body.data?.summary) {
            console.log('Revenue summary:', JSON.stringify(r.body.data.summary));
            check('Total revenue > 0', Number(r.body.data.summary.totalRevenue) > 0);
        }

        // 14. RBAC: Doctor cannot create bill
        console.log('\n--- RBAC: Doctor creates bill (should fail) ---');
        r = await fetchReq('POST', '/api/bills', {
            appointmentId: apptId,
            consultationFee: 100,
            paymentMode: 'Cash'
        }, doctorToken);
        check('Doctor bill creation returns 403', r.status === 403);

        // 15. RBAC: Receptionist cannot list bills
        console.log('\n--- RBAC: Receptionist lists bills (should fail) ---');
        r = await fetchReq('GET', '/api/bills?from=2026-12-01&to=2026-12-31', null, receptionToken);
        check('Receptionist bill list returns 403', r.status === 403);

        // 16. Unauthenticated request (should fail)
        console.log('\n--- Unauthenticated access (should fail) ---');
        r = await fetchReq('GET', '/api/patients');
        check('Unauthenticated returns 401', r.status === 401);

        // 17. Invalid login
        console.log('\n--- Invalid login ---');
        r = await fetchReq('POST', '/api/auth/login', { email: 'wrong@clinic.com', password: 'wrong' });
        check('Invalid login returns 401', r.status === 401);

    } catch (err) {
        console.error('TEST ERROR:', err.message);
    }

    console.log(`\n=== RESULTS: ${passed} passed, ${failed} failed ===`);
    server.close();
    process.exit(failed > 0 ? 1 : 0);
}

server.on('error', (err) => {
    console.error('Server error:', err.message);
    process.exit(1);
});
