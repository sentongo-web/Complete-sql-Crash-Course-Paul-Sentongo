-- ============================================================
-- File: datasets/hospital/create_tables_postgres.sql
-- Dataset: Kampala General Hospital (fictional)
-- Author: Paul Sentongo
-- ============================================================

DROP TABLE IF EXISTS prescriptions CASCADE;
DROP TABLE IF EXISTS diagnoses CASCADE;
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS patients CASCADE;
DROP TABLE IF EXISTS doctors CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

CREATE TABLE departments (
    department_id   SERIAL PRIMARY KEY,
    department_name VARCHAR(150) NOT NULL UNIQUE,
    floor_number    INTEGER
);

CREATE TABLE doctors (
    doctor_id       SERIAL PRIMARY KEY,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    specialization  VARCHAR(150),
    department_id   INTEGER REFERENCES departments(department_id),
    phone           VARCHAR(20),
    email           VARCHAR(200),
    hire_date       DATE,
    is_active       BOOLEAN DEFAULT TRUE
);

CREATE TABLE patients (
    patient_id      SERIAL PRIMARY KEY,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    date_of_birth   DATE NOT NULL,
    gender          VARCHAR(10),
    phone           VARCHAR(20),
    district        VARCHAR(100),
    blood_type      VARCHAR(5),
    registered_at   TIMESTAMP DEFAULT NOW()
);

CREATE TABLE appointments (
    appointment_id   SERIAL PRIMARY KEY,
    patient_id       INTEGER REFERENCES patients(patient_id),
    doctor_id        INTEGER REFERENCES doctors(doctor_id),
    department_id    INTEGER REFERENCES departments(department_id),
    appointment_date TIMESTAMP NOT NULL,
    reason           TEXT,
    status           VARCHAR(50) DEFAULT 'scheduled',
    notes            TEXT,
    fee_charged      DECIMAL(10,2),
    created_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE diagnoses (
    diagnosis_id    SERIAL PRIMARY KEY,
    appointment_id  INTEGER REFERENCES appointments(appointment_id),
    patient_id      INTEGER REFERENCES patients(patient_id),
    icd_code        VARCHAR(20),
    diagnosis_name  VARCHAR(300) NOT NULL,
    severity        VARCHAR(50),
    diagnosed_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE prescriptions (
    prescription_id  SERIAL PRIMARY KEY,
    appointment_id   INTEGER REFERENCES appointments(appointment_id),
    patient_id       INTEGER REFERENCES patients(patient_id),
    medication_name  VARCHAR(200) NOT NULL,
    dosage           VARCHAR(100),
    duration_days    INTEGER,
    prescribed_at    TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor  ON appointments(doctor_id);
CREATE INDEX idx_appointments_date    ON appointments(appointment_date);
CREATE INDEX idx_appointments_status  ON appointments(status);

SELECT 'Hospital schema created!' AS status;
