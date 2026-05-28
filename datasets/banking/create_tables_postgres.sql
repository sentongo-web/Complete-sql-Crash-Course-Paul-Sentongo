-- ============================================================
-- File: datasets/banking/create_tables_postgres.sql
-- Dataset: EastAfrica Bank (fictional)
-- Author: Paul Sentongo
-- ============================================================

DROP TABLE IF EXISTS fraud_flags CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS accounts CASCADE;
DROP TABLE IF EXISTS bank_customers CASCADE;
DROP TABLE IF EXISTS branches CASCADE;

CREATE TABLE branches (
    branch_id    SERIAL PRIMARY KEY,
    branch_name  VARCHAR(200) NOT NULL,
    city         VARCHAR(100),
    country      VARCHAR(100) DEFAULT 'Uganda',
    opened_date  DATE
);

CREATE TABLE bank_customers (
    customer_id    SERIAL PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    id_number      VARCHAR(50) UNIQUE NOT NULL,
    phone          VARCHAR(20),
    email          VARCHAR(200),
    district       VARCHAR(100),
    country        VARCHAR(100) DEFAULT 'Uganda',
    date_of_birth  DATE,
    occupation     VARCHAR(100),
    registered_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE accounts (
    account_id      SERIAL PRIMARY KEY,
    customer_id     INTEGER REFERENCES bank_customers(customer_id),
    branch_id       INTEGER REFERENCES branches(branch_id),
    account_number  VARCHAR(20) UNIQUE NOT NULL,
    account_type    VARCHAR(50) NOT NULL,  -- 'savings','checking','business','fixed_deposit'
    balance         DECIMAL(15,2) DEFAULT 0.00,
    currency        VARCHAR(5) DEFAULT 'UGX',
    opened_at       TIMESTAMP DEFAULT NOW(),
    is_active       BOOLEAN DEFAULT TRUE
);

CREATE TABLE transactions (
    transaction_id    SERIAL PRIMARY KEY,
    account_id        INTEGER REFERENCES accounts(account_id),
    transaction_type  VARCHAR(50) NOT NULL,  -- 'deposit','withdrawal','transfer','payment'
    amount            DECIMAL(15,2) NOT NULL,
    balance_after     DECIMAL(15,2),
    channel           VARCHAR(50),  -- 'branch','atm','mobile_banking','online'
    description       TEXT,
    reference_no      VARCHAR(50) UNIQUE,
    recipient_account VARCHAR(20),
    created_at        TIMESTAMP DEFAULT NOW()
);

CREATE TABLE fraud_flags (
    flag_id         SERIAL PRIMARY KEY,
    transaction_id  INTEGER REFERENCES transactions(transaction_id),
    account_id      INTEGER REFERENCES accounts(account_id),
    flag_reason     TEXT NOT NULL,
    risk_score      INTEGER,    -- 1-100, higher = more suspicious
    is_confirmed    BOOLEAN DEFAULT FALSE,
    flagged_at      TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_transactions_account    ON transactions(account_id);
CREATE INDEX idx_transactions_created_at ON transactions(created_at);
CREATE INDEX idx_transactions_type       ON transactions(transaction_type);
CREATE INDEX idx_accounts_customer       ON accounts(customer_id);

SELECT 'Banking schema created!' AS status;
