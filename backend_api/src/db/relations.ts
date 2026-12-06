// import { defineRelations } from 'drizzle-orm';
// import * as schema from './schema.js';



// export const usersRelations = Relation(users, ({ many }) => ({
//     appointments: many(appointments),
// }));

// export const patientsRelations = relations(patients, ({ many }) => ({
//     appointments: many(appointments),
// }));

// export const appointmentsRelations = relations(appointments, ({ one }) => ({
//     patient: one(patients, {
//         fields: [appointments.patientId],
//         references: [patients.id],
//     }),
//     doctor: one(users, {
//         fields: [appointments.doctorId],
//         references: [users.id],
//     }),
//     prescription: one(prescriptions, {
//         fields: [appointments.id],
//         references: [prescriptions.appointmentId],
//     }),
//     bill: one(bills, {
//         fields: [appointments.id],
//         references: [bills.appointmentId],
//     }),
// }));

// export const prescriptionsRelations = relations(
//     prescriptions,
//     ({ one, many }) => ({
//         appointment: one(appointments, {
//             fields: [prescriptions.appointmentId],
//             references: [appointments.id],
//         }),
//         items: many(prescriptionItems),
//     }),
// );

// export const prescriptionItemsRelations = relations(
//     prescriptionItems,
//     ({ one }) => ({
//         prescription: one(prescriptions, {
//             fields: [prescriptionItems.prescriptionId],
//             references: [prescriptions.id],
//         }),
//     }),
// );

// export const billsRelations = relations(bills, ({ one }) => ({
//     appointment: one(appointments, {
//         fields: [bills.appointmentId],
//         references: [appointments.id],
//     }),
// }));
