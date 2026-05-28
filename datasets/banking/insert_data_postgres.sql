-- ============================================================
-- File: datasets/banking/insert_data_postgres.sql
-- Author: Paul Sentongo
-- Run AFTER create_tables_postgres.sql
-- ============================================================

INSERT INTO branches (branch_name, city, country, opened_date) VALUES
    ('Kampala Main Branch',      'Kampala',   'Uganda', '2010-01-15'),
    ('Nakasero Branch',          'Kampala',   'Uganda', '2012-06-01'),
    ('Gulu Branch',              'Gulu',      'Uganda', '2014-03-20'),
    ('Mbarara Branch',           'Mbarara',   'Uganda', '2015-09-01'),
    ('Nairobi Branch',           'Nairobi',   'Kenya',  '2018-04-10'),
    ('Kigali Branch',            'Kigali',    'Rwanda', '2020-07-01');

INSERT INTO bank_customers (first_name, last_name, id_number, phone, district, country, date_of_birth, occupation) VALUES
    ('Amina',    'Nalwanga',  'CM900315001', '+256701001001', 'Kampala',    'Uganda', '1990-03-15', 'Teacher'),
    ('John',     'Ssali',     'CM720722002', '+256701001002', 'Wakiso',     'Uganda', '1972-07-22', 'Trader'),
    ('Grace',    'Mensah',    'GH921108003', '+233241001003', 'Accra',      'Ghana',  '1992-11-08', 'Nurse'),
    ('Samuel',   'Osei',      'GH880130004', '+233241001004', 'Kumasi',     'Ghana',  '1988-01-30', 'Engineer'),
    ('Michael',  'Ssemakula', 'CM841231005', '+256701001005', 'Kampala',    'Uganda', '1984-12-31', 'Business Owner'),
    ('Fatuma',   'Diallo',    'SN950517006', '+221771001006', 'Dakar',      'Senegal','1995-05-17', 'Accountant'),
    ('Agnes',    'Nambi',     'CM870812007', '+256701001007', 'Mbarara',    'Uganda', '1987-08-12', 'Farmer'),
    ('David',    'Kamau',     'KE860619008', '+254701001008', 'Nairobi',    'Kenya',  '1986-06-19', 'Software Developer'),
    ('Rebecca',  'Atim',      'CM940228009', '+256701001009', 'Gulu',       'Uganda', '1994-02-28', 'Nurse'),
    ('Francis',  'Kato',      'CM881104010', '+256701001010', 'Jinja',      'Uganda', '1988-11-04', 'Mechanic'),
    ('Catherine','Uwimana',   'RW960922011', '+250781001011', 'Kigali',     'Rwanda', '1996-09-22', 'Accountant'),
    ('Ibrahim',  'Sesay',     'SL910716012', '+232231001012', 'Freetown',   'Sierra Leone', '1991-07-16', 'Teacher'),
    ('Josephine','Nakato',    'CM990307013', '+256701001013', 'Kampala',    'Uganda', '1999-03-07', 'Student'),
    ('Patrick',  'Ogenga',    'CM850420014', '+256701001014', 'Lira',       'Uganda', '1985-04-20', 'Police Officer'),
    ('Mercy',    'Wanjiku',   'KE930418015', '+254701001015', 'Nairobi',    'Kenya',  '1993-04-18', 'Doctor');

INSERT INTO accounts (customer_id, branch_id, account_number, account_type, balance) VALUES
    (1,  1, 'UG001000001', 'savings',        5420000.00),
    (2,  1, 'UG001000002', 'checking',       1850000.00),
    (3,  2, 'UG002000003', 'savings',        3200000.00),
    (4,  2, 'UG002000004', 'business',       28500000.00),
    (5,  1, 'UG001000005', 'business',       85000000.00),
    (5,  1, 'UG001000006', 'savings',        4200000.00),  -- Michael has 2 accounts
    (6,  5, 'KE005000007', 'savings',        950000.00),
    (7,  4, 'UG004000008', 'savings',        2100000.00),
    (8,  5, 'KE005000009', 'checking',       12000000.00),
    (9,  3, 'UG003000010', 'savings',        780000.00),
    (10, 1, 'UG001000011', 'savings',        4500000.00),
    (11, 6, 'RW006000012', 'savings',        1800000.00),
    (12, 5, 'KE005000013', 'business',       6700000.00),
    (13, 2, 'UG002000014', 'savings',        320000.00),
    (14, 3, 'UG003000015', 'savings',        1250000.00),
    (15, 5, 'KE005000016', 'checking',       9800000.00);

INSERT INTO transactions (account_id, transaction_type, amount, balance_after, channel, description, reference_no, created_at) VALUES
    -- Normal daily transactions
    (1,  'deposit',    500000,   5920000,  'branch',         'Salary deposit',        'TXN20241101001', '2024-11-01 09:15:00'),
    (2,  'withdrawal', 200000,   1650000,  'atm',            'Cash withdrawal',       'TXN20241101002', '2024-11-01 10:30:00'),
    (3,  'deposit',    1000000,  4200000,  'mobile_banking', 'Business income',       'TXN20241101003', '2024-11-01 11:00:00'),
    (5,  'deposit',    5000000,  90000000, 'branch',         'Business revenue',      'TXN20241102001', '2024-11-02 09:00:00'),
    (1,  'withdrawal', 300000,   5620000,  'atm',            'Groceries',             'TXN20241103001', '2024-11-03 14:20:00'),
    (4,  'deposit',    3000000,  31500000, 'branch',         'Client payment',        'TXN20241103002', '2024-11-03 15:00:00'),
    (8,  'deposit',    800000,   12800000, 'mobile_banking', 'Salary',                'TXN20241104001', '2024-11-04 08:30:00'),
    (10, 'deposit',    500000,   5000000,  'branch',         'Business income',       'TXN20241104002', '2024-11-04 10:00:00'),
    (2,  'payment',    150000,   1500000,  'online',         'Utility bill',          'TXN20241105001', '2024-11-05 09:00:00'),
    (6,  'withdrawal', 400000,   3800000,  'atm',            'Cash',                  'TXN20241105002', '2024-11-05 11:30:00'),
    (1,  'transfer',   200000,   5420000,  'mobile_banking', 'Send money to family',  'TXN20241106001', '2024-11-06 13:00:00'),
    (9,  'deposit',    2000000,  14000000, 'branch',         'Project payment',       'TXN20241107001', '2024-11-07 09:30:00'),
    (3,  'withdrawal', 500000,   3700000,  'atm',            'Cash withdrawal',       'TXN20241108001', '2024-11-08 10:15:00'),
    (5,  'withdrawal', 2000000,  88000000, 'branch',         'Supplier payment',      'TXN20241108002', '2024-11-08 14:00:00'),
    (11, 'deposit',    300000,   2100000,  'mobile_banking', 'Freelance income',      'TXN20241109001', '2024-11-09 08:00:00'),
    (15, 'deposit',    500000,   10300000, 'branch',         'Salary',                'TXN20241110001', '2024-11-10 09:00:00'),
    (4,  'withdrawal', 1000000,  30500000, 'branch',         'Rent payment',          'TXN20241111001', '2024-11-11 10:00:00'),
    (7,  'deposit',    200000,   1150000,  'mobile_banking', 'Transfer received',     'TXN20241111002', '2024-11-11 11:00:00'),
    (2,  'deposit',    500000,   2000000,  'branch',         'Business sales',        'TXN20241112001', '2024-11-12 09:30:00'),
    (13, 'deposit',    100000,   420000,   'mobile_banking', 'School fees refund',    'TXN20241112002', '2024-11-12 10:00:00'),
    -- Suspicious/large transactions for fraud analysis exercises
    (5,  'withdrawal', 15000000, 73000000, 'branch',         'Large cash withdrawal', 'TXN20241113001', '2024-11-13 02:30:00'),  -- 2:30 AM!
    (4,  'transfer',   10000000, 20500000, 'online',         'Wire transfer',         'TXN20241113002', '2024-11-13 03:15:00'),  -- 3:15 AM!
    (5,  'withdrawal', 8000000,  65000000, 'atm',            'ATM max withdrawal',    'TXN20241113003', '2024-11-13 03:45:00'),  -- 3:45 AM!
    (9,  'deposit',    20000000, 34000000, 'branch',         'Large cash deposit',    'TXN20241114001', '2024-11-14 10:00:00'),  -- unusually large
    (1,  'transfer',   5000000,  420000,   'online',         'Transfer out',          'TXN20241115001', '2024-11-15 04:00:00'),  -- 4 AM, large
    -- More normal transactions
    (1,  'deposit',    500000,   920000,   'mobile_banking', 'Salary received',       'TXN20241118001', '2024-11-18 08:00:00'),
    (8,  'withdrawal', 300000,   13500000, 'atm',            'Cash',                  'TXN20241118002', '2024-11-18 09:15:00'),
    (10, 'payment',    250000,   4750000,  'online',         'Insurance premium',     'TXN20241119001', '2024-11-19 10:00:00'),
    (12, 'deposit',    500000,   7200000,  'branch',         'Business revenue',      'TXN20241120001', '2024-11-20 11:30:00'),
    (14, 'deposit',    300000,   1550000,  'mobile_banking', 'Family support',        'TXN20241121001', '2024-11-21 09:00:00'),
    (3,  'withdrawal', 400000,   3300000,  'atm',            'Shopping',              'TXN20241122001', '2024-11-22 14:00:00'),
    (6,  'deposit',    600000,   4400000,  'mobile_banking', 'Income',                'TXN20241123001', '2024-11-23 08:30:00'),
    (15, 'withdrawal', 500000,   9800000,  'atm',            'Cash',                  'TXN20241124001', '2024-11-24 10:00:00'),
    (11, 'payment',    100000,   2000000,  'online',         'Subscription',          'TXN20241125001', '2024-11-25 09:00:00'),
    (2,  'deposit',    700000,   2700000,  'branch',         'Sales revenue',         'TXN20241126001', '2024-11-26 11:00:00'),
    (7,  'withdrawal', 200000,   950000,   'mobile_banking', 'Transfer',              'TXN20241127001', '2024-11-27 13:00:00'),
    (13, 'deposit',    50000,    470000,   'mobile_banking', 'Gift',                  'TXN20241128001', '2024-11-28 10:00:00'),
    (9,  'withdrawal', 1000000,  33000000, 'branch',         'Business expense',      'TXN20241129001', '2024-11-29 09:30:00'),
    (5,  'deposit',    10000000, 75000000, 'branch',         'Business revenue',      'TXN20241130001', '2024-11-30 10:00:00');

-- Flag the suspicious transactions
INSERT INTO fraud_flags (transaction_id, account_id, flag_reason, risk_score) VALUES
    (21, 5, 'Large withdrawal at 2:30 AM from branch channel',  85),
    (22, 4, 'Large wire transfer at 3:15 AM',                   90),
    (23, 5, 'ATM max withdrawal 15 min after large branch withdrawal', 88),
    (24, 9, 'Unusually large cash deposit from unknown source', 72),
    (25, 1, 'Transfer at 4 AM draining 85% of account balance', 78);

SELECT 'Banking data inserted!' AS status;
SELECT 'Transactions: ' || COUNT(*) FROM transactions;
SELECT 'Fraud flags: ' || COUNT(*) FROM fraud_flags;
