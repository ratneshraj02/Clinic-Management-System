-- Clinic & Appointment Management Software
-- Database Schema (MySQL)
-- Run this script to initialize the database for the REST API backend.

CREATE DATABASE IF NOT EXISTS app_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE app_db;

-- -----------------------------------------------------
-- 1. Users (Admin, Doctor, Reception)
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    role ENUM('Admin', 'Doctor', 'Reception') NOT NULL,
    specialization VARCHAR(100),
    fee DECIMAL(10, 2),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------------
-- 2. Patients
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS patients (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    patient_code VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    age INT NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    phone VARCHAR(20) NOT NULL,
    blood_group VARCHAR(10),
    address TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------------
-- 3. Appointments
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS appointments (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    patient_id INT UNSIGNED NOT NULL,
    doctor_id INT UNSIGNED NOT NULL,
    appt_date DATETIME NOT NULL,
    token_no INT NOT NULL,
    status ENUM('Waiting', 'In Consultation', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Waiting',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_appointments_patient
        FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE,
    CONSTRAINT fk_appointments_doctor
        FOREIGN KEY (doctor_id) REFERENCES users(id) ON DELETE RESTRICT,
    INDEX idx_appointments_doctor_date (doctor_id, appt_date),
    INDEX idx_appointments_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------------
-- 4. Prescriptions
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS prescriptions (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    appointment_id INT UNSIGNED NOT NULL UNIQUE,
    bp VARCHAR(20),
    weight DECIMAL(5, 2),
    temp DECIMAL(4, 1),
    diagnosis TEXT NOT NULL,
    follow_up_date DATE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_prescriptions_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------------
-- 5. Prescription Items
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS prescription_items (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    prescription_id INT UNSIGNED NOT NULL,
    medicine_name VARCHAR(150) NOT NULL,
    dosage VARCHAR(100) NOT NULL,
    duration_days INT NOT NULL,
    notes TEXT,
    PRIMARY KEY (id),
    CONSTRAINT fk_prescription_items_prescription
        FOREIGN KEY (prescription_id) REFERENCES prescriptions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------------
-- 6. Bills
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS bills (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    appointment_id INT UNSIGNED NOT NULL UNIQUE,
    bill_no VARCHAR(50) NOT NULL UNIQUE,
    consultation_fee DECIMAL(10, 2) NOT NULL,
    extra_charges DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_mode ENUM('Cash', 'Card', 'UPI', 'Insurance') NOT NULL,
    payment_status ENUM('Pending', 'Paid', 'Cancelled') NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_bills_appointment
        FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
    INDEX idx_bills_created_at (created_at),
    INDEX idx_bills_payment_status (payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- -----------------------------------------------------
-- Seed: Initial Admin Account
-- -----------------------------------------------------
-- Email: admin@clinic.com
-- Password: admin123
-- (Password is bcrypt-hashed; generated with bcryptjs cost 10)
INSERT INTO users (full_name, role, specialization, fee, email, password_hash)
VALUES (
    'System Administrator',
    'Admin',
    NULL,
    NULL,
    'admin@clinic.com',
    '$2b$10$ZuZcwkPBLHQgLGOHh2CCaumC1VQb0aVUXe2T3tAjMKW640.FZwL9S'
) ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash);

-- -----------------------------------------------------
-- Seed: Sample Doctor (optional, for testing)
-- -----------------------------------------------------
-- Email: doctor@clinic.com
-- Password: doctor123
INSERT INTO users (full_name, role, specialization, fee, email, password_hash)
VALUES (
    'Dr. John Smith',
    'Doctor',
    'General Medicine',
    500.00,
    'doctor@clinic.com',
    '$2b$10$ij2m0rwwPl.as3jgrfk0lewPuFuonNWd0fY1PT9qPRn7l1x3d6yYW'
) ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash);

-- -----------------------------------------------------
-- Seed: Sample Receptionist (optional, for testing)
-- -----------------------------------------------------
-- Email: reception@clinic.com
-- Password: reception123
INSERT INTO users (full_name, role, specialization, fee, email, password_hash)
VALUES (
    'Neha Receptionist',
    'Reception',
    NULL,
    NULL,
    'reception@clinic.com',
    '$2b$10$ggd/ry2S6CG9Jrxfk82Dxe.uxfDhOwuoudALUMTZXmw38mYzOZefK'
) ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash);
