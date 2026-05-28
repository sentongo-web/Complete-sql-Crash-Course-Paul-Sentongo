-- ============================================================
-- File: datasets/hospital/insert_data_postgres.sql
-- Author: Paul Sentongo
-- Run AFTER create_tables_postgres.sql
-- ============================================================

INSERT INTO departments (department_name, floor_number) VALUES
    ('Outpatient',        1),
    ('Emergency',         1),
    ('Pediatrics',        2),
    ('Maternity',         2),
    ('Surgery',           3),
    ('Cardiology',        3),
    ('Internal Medicine', 2),
    ('Radiology',         1);

INSERT INTO doctors (first_name, last_name, specialization, department_id, phone, hire_date) VALUES
    ('Emmanuel', 'Mutebi',    'General Practice',   1, '+256701000001', '2015-03-01'),
    ('Sarah',    'Nakato',    'Pediatrics',          3, '+256701000002', '2016-06-15'),
    ('David',    'Ogenga',    'Emergency Medicine',  2, '+256701000003', '2018-01-10'),
    ('Grace',    'Akello',    'Obstetrics',          4, '+256701000004', '2017-09-20'),
    ('Robert',   'Ssebunya',  'General Surgery',     5, '+256701000005', '2014-05-01'),
    ('Christine','Apio',      'Cardiology',          6, '+256701000006', '2019-11-15'),
    ('Moses',    'Okello',    'Internal Medicine',   7, '+256701000007', '2020-02-28'),
    ('Florence', 'Nalwoga',   'General Practice',    1, '+256701000008', '2021-07-01');

INSERT INTO patients (first_name, last_name, date_of_birth, gender, phone, district, blood_type) VALUES
    ('Amina',    'Nakayima',   '1985-03-15', 'Female', '+256702000001', 'Kampala',   'A+'),
    ('John',     'Ssali',      '1972-07-22', 'Male',   '+256702000002', 'Wakiso',    'O+'),
    ('Grace',    'Nantume',    '1990-11-08', 'Female', '+256702000003', 'Mukono',    'B+'),
    ('Samuel',   'Kato',       '1965-01-30', 'Male',   '+256702000004', 'Jinja',     'AB+'),
    ('Fatuma',   'Nabirye',    '2018-05-17', 'Female', '+256702000005', 'Kampala',   'O-'),
    ('Patrick',  'Mugenyi',    '1988-09-03', 'Male',   '+256702000006', 'Gulu',      'A-'),
    ('Esther',   'Nambi',      '1995-04-25', 'Female', '+256702000007', 'Kampala',   'B-'),
    ('Michael',  'Lubega',     '1978-12-11', 'Male',   '+256702000008', 'Mbarara',   'O+'),
    ('Rebecca',  'Atim',       '2010-08-14', 'Female', '+256702000009', 'Lira',      'A+'),
    ('Joseph',   'Okello',     '1955-02-28', 'Male',   '+256702000010', 'Kampala',   'O+'),
    ('Mary',     'Nagawa',     '1998-06-19', 'Female', '+256702000011', 'Wakiso',    'B+'),
    ('Daniel',   'Serunjogi',  '2005-10-05', 'Male',   '+256702000012', 'Kampala',   'AB-'),
    ('Agnes',    'Mukasa',     '1945-12-31', 'Female', '+256702000013', 'Masaka',    'O+'),
    ('Peter',    'Waiswa',     '1982-03-07', 'Male',   '+256702000014', 'Mbale',     'A+'),
    ('Harriet',  'Nansubuga',  '2020-07-16', 'Female', '+256702000015', 'Kampala',   'B+'),
    ('Charles',  'Tumwine',    '1975-09-22', 'Male',   '+256702000016', 'Kabale',    'O-'),
    ('Lydia',    'Namutebi',   '1992-11-04', 'Female', '+256702000017', 'Kampala',   'A+'),
    ('Ronald',   'Byaruhanga', '1968-04-18', 'Male',   '+256702000018', 'Fort Portal','O+'),
    ('Doreen',   'Akello',     '2000-01-29', 'Female', '+256702000019', 'Soroti',    'AB+'),
    ('Francis',  'Ssenoga',    '1980-08-12', 'Male',   '+256702000020', 'Kampala',   'B+');

INSERT INTO appointments
    (patient_id, doctor_id, department_id, appointment_date, reason, status, fee_charged)
VALUES
    (1,  1, 1, '2024-09-02 09:00', 'Routine checkup',          'completed', 50000),
    (2,  7, 7, '2024-09-03 10:30', 'Chest pain',               'completed', 80000),
    (3,  2, 3, '2024-09-04 11:00', 'Child fever',              'completed', 50000),
    (4,  6, 6, '2024-09-05 14:00', 'Heart palpitations',       'completed', 120000),
    (5,  2, 3, '2024-09-06 09:30', 'Vaccination',              'completed', 30000),
    (6,  3, 2, '2024-09-09 08:00', 'Road accident injuries',   'completed', 200000),
    (7,  1, 1, '2024-09-10 10:00', 'Malaria symptoms',         'no_show',   NULL),
    (8,  7, 7, '2024-09-11 11:30', 'Diabetes management',      'completed', 80000),
    (9,  2, 3, '2024-09-12 09:00', 'Growth checkup',           'completed', 50000),
    (10, 7, 7, '2024-09-15 14:00', 'Hypertension review',      'completed', 80000),
    (1,  1, 1, '2024-09-16 09:00', 'Follow-up malaria',        'completed', 40000),
    (11, 4, 4, '2024-09-17 10:00', 'Prenatal checkup',         'completed', 70000),
    (12, 2, 3, '2024-09-18 11:00', 'Sore throat',              'completed', 50000),
    (13, 7, 7, '2024-09-19 14:00', 'Arthritis pain',           'completed', 80000),
    (14, 5, 5, '2024-09-23 08:00', 'Appendix surgery consult', 'completed', 150000),
    (3,  8, 1, '2024-10-01 09:00', 'Typhoid symptoms',         'completed', 50000),
    (2,  6, 6, '2024-10-02 10:30', 'ECG review',               'completed', 100000),
    (7,  1, 1, '2024-10-03 11:00', 'Malaria symptoms',         'completed', 50000),
    (15, 2, 3, '2024-10-04 09:00', 'Baby fever',               'no_show',   NULL),
    (16, 7, 7, '2024-10-07 14:00', 'Hypertension',             'completed', 80000),
    (17, 4, 4, '2024-10-08 10:00', 'Prenatal 32 weeks',        'completed', 70000),
    (18, 5, 5, '2024-10-09 08:00', 'Hernia consultation',      'completed', 150000),
    (4,  6, 6, '2024-10-10 11:00', 'Cardiac follow-up',        'no_show',   NULL),
    (19, 1, 1, '2024-10-14 09:00', 'Annual checkup',           'completed', 50000),
    (20, 7, 7, '2024-10-15 10:30', 'Diabetes control',         'completed', 80000),
    (1,  8, 1, '2024-11-01 09:00', 'Flu symptoms',             'completed', 40000),
    (5,  2, 3, '2024-11-04 09:00', 'Child nutrition',          'completed', 50000),
    (8,  7, 7, '2024-11-05 11:00', 'Diabetes follow-up',       'completed', 80000),
    (10, 6, 6, '2024-11-06 14:00', 'Blood pressure spike',     'cancelled', NULL),
    (13, 1, 1, '2024-11-07 09:30', 'Joint pain',               'completed', 50000),
    (2,  5, 5, '2024-11-11 08:00', 'Post-op review',           'completed', 100000),
    (11, 4, 4, '2024-11-12 10:00', 'Prenatal 36 weeks',        'completed', 70000),
    (7,  3, 2, '2024-11-13 08:30', 'Severe abdominal pain',    'completed', 150000),
    (14, 5, 5, '2024-11-14 09:00', 'Pre-surgery assessment',   'completed', 120000),
    (20, 6, 6, '2024-11-18 11:00', 'Cardio stress test',       'completed', 180000);

INSERT INTO diagnoses (appointment_id, patient_id, icd_code, diagnosis_name, severity) VALUES
    (1,  1,  'Z00.0', 'General adult medical examination', 'mild'),
    (2,  2,  'I20.9', 'Angina pectoris',                   'moderate'),
    (3,  3,  'R50.9', 'Fever, unspecified',                'mild'),
    (4,  4,  'I49.9', 'Cardiac arrhythmia',                'moderate'),
    (6,  6,  'S09.9', 'Head injury',                       'severe'),
    (8,  8,  'E11.9', 'Type 2 diabetes mellitus',          'moderate'),
    (10, 10, 'I10',   'Essential hypertension',            'moderate'),
    (18, 7,  'B54',   'Unspecified malaria',               'mild'),
    (20, 16, 'I10',   'Essential hypertension',            'moderate'),
    (25, 20, 'E11.9', 'Type 2 diabetes mellitus',          'moderate');

INSERT INTO prescriptions (appointment_id, patient_id, medication_name, dosage, duration_days) VALUES
    (1,  1,  'Paracetamol',  '500mg twice daily',  5),
    (3,  3,  'Paracetamol',  '250mg three times',  3),
    (8,  8,  'Metformin',    '500mg twice daily',  90),
    (10, 10, 'Amlodipine',   '5mg once daily',     30),
    (18, 7,  'Artemether',   'AL 80mg/480mg',      3),
    (20, 16, 'Lisinopril',   '10mg once daily',    30),
    (25, 20, 'Metformin',    '1000mg twice daily', 90);

SELECT 'Hospital data inserted!' AS status;
