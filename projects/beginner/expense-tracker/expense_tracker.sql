-- ============================================================
-- Project: Personal Expense Tracker
-- Level: Beginner
-- Author: Paul Sentongo — SQL Made Simple
-- Description: Build a complete expense tracking database
--              from scratch. Perfect first real SQL project.
-- ============================================================

-- ─── PART 1: BUILD THE DATABASE ────────────────────────────

CREATE TABLE expense_categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    monthly_budget DECIMAL(10,2),
    color_code    VARCHAR(7)  -- e.g., '#FF5733' for UI display
);

CREATE TABLE expenses (
    expense_id    SERIAL PRIMARY KEY,
    category_id   INTEGER REFERENCES expense_categories(category_id),
    description   VARCHAR(300) NOT NULL,
    amount        DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    expense_date  DATE NOT NULL DEFAULT CURRENT_DATE,
    payment_method VARCHAR(50) DEFAULT 'cash',
    notes         TEXT
);

CREATE TABLE income (
    income_id     SERIAL PRIMARY KEY,
    source        VARCHAR(200) NOT NULL,
    amount        DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    income_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    is_recurring  BOOLEAN DEFAULT FALSE,
    notes         TEXT
);

-- ─── PART 2: LOAD SAMPLE DATA ──────────────────────────────

INSERT INTO expense_categories (category_name, monthly_budget, color_code) VALUES
    ('Food & Groceries',    400000, '#FF6B6B'),
    ('Transport',           150000, '#4ECDC4'),
    ('Housing & Utilities', 800000, '#45B7D1'),
    ('Healthcare',          100000, '#96CEB4'),
    ('Entertainment',        80000, '#FFEAA7'),
    ('Education',           200000, '#DDA0DD'),
    ('Clothing',             80000, '#98D8C8'),
    ('Savings',             500000, '#77DD77'),
    ('Miscellaneous',        50000, '#FFB347');

INSERT INTO income (source, amount, income_date, is_recurring) VALUES
    ('Monthly Salary',    2500000, '2024-11-01', TRUE),
    ('Freelance Project',  800000, '2024-11-08', FALSE),
    ('Side Business',      350000, '2024-11-15', FALSE),
    ('Monthly Salary',    2500000, '2024-10-01', TRUE),
    ('Freelance Project',  450000, '2024-10-12', FALSE);

INSERT INTO expenses (category_id, description, amount, expense_date, payment_method) VALUES
    (1, 'Groceries at Nakumatt',         125000, '2024-11-01', 'cash'),
    (2, 'Boda boda to work (week)',        56000, '2024-11-01', 'cash'),
    (3, 'Monthly rent',                  650000, '2024-11-02', 'mobile_money'),
    (3, 'Electricity bill (UMEME)',        85000, '2024-11-03', 'mobile_money'),
    (1, 'Market shopping - Owino',         78000, '2024-11-05', 'cash'),
    (5, 'Movie tickets - Century Cinemax', 35000, '2024-11-06', 'card'),
    (6, 'Study materials',                 45000, '2024-11-08', 'cash'),
    (2, 'Taxi to airport',                 80000, '2024-11-09', 'cash'),
    (4, 'Clinic visit',                    50000, '2024-11-10', 'mobile_money'),
    (4, 'Prescription medication',         35000, '2024-11-10', 'cash'),
    (1, 'Restaurant lunch (work days)',    120000, '2024-11-11', 'cash'),
    (7, 'New work shoes',                 180000, '2024-11-12', 'card'),
    (3, 'Internet bill (MTN)',             60000, '2024-11-13', 'mobile_money'),
    (5, 'Streaming services',              25000, '2024-11-14', 'card'),
    (1, 'Supermarket run',                 95000, '2024-11-15', 'card'),
    (2, 'Bus fare (2 weeks)',              48000, '2024-11-16', 'cash'),
    (9, 'Birthday gift for friend',        45000, '2024-11-17', 'cash'),
    (1, 'Groceries',                       88000, '2024-11-19', 'cash'),
    (6, 'Online course subscription',      70000, '2024-11-20', 'card'),
    (8, 'Monthly savings transfer',       500000, '2024-11-25', 'mobile_money'),
    (2, 'Fuel (motorbike)',                 40000, '2024-11-26', 'cash'),
    (1, 'End of month groceries',          110000, '2024-11-28', 'cash'),
    (9, 'Miscellaneous small expenses',    28000, '2024-11-30', 'cash');

-- ─── PART 3: ANALYSIS QUERIES ──────────────────────────────

-- Query 1: Monthly spending summary
SELECT
    TO_CHAR(expense_date, 'Month YYYY') AS month,
    COUNT(*) AS transactions,
    SUM(amount) AS total_spent,
    ROUND(AVG(amount), 0) AS avg_per_transaction
FROM expenses
GROUP BY TO_CHAR(expense_date, 'Month YYYY'), DATE_TRUNC('month', expense_date)
ORDER BY DATE_TRUNC('month', expense_date);

-- Query 2: Spending by category vs budget
SELECT
    ec.category_name,
    ec.monthly_budget,
    COALESCE(SUM(e.amount), 0) AS actual_spent,
    COALESCE(SUM(e.amount), 0) - ec.monthly_budget AS budget_variance,
    CASE
        WHEN COALESCE(SUM(e.amount), 0) > ec.monthly_budget THEN 'OVER BUDGET'
        WHEN COALESCE(SUM(e.amount), 0) > ec.monthly_budget * 0.8 THEN 'Near Limit'
        ELSE 'On Track'
    END AS budget_status
FROM expense_categories ec
LEFT JOIN expenses e ON ec.category_id = e.category_id
    AND e.expense_date >= '2024-11-01'
    AND e.expense_date < '2024-12-01'
GROUP BY ec.category_id, ec.category_name, ec.monthly_budget
ORDER BY actual_spent DESC;

-- Query 3: Income vs expenses for November
WITH nov_income AS (
    SELECT SUM(amount) AS total_income
    FROM income
    WHERE income_date >= '2024-11-01' AND income_date < '2024-12-01'
),
nov_expenses AS (
    SELECT SUM(amount) AS total_expenses
    FROM expenses
    WHERE expense_date >= '2024-11-01' AND expense_date < '2024-12-01'
)
SELECT
    ni.total_income,
    ne.total_expenses,
    ni.total_income - ne.total_expenses AS net_savings,
    ROUND(ne.total_expenses / ni.total_income * 100, 1) AS expense_pct_of_income
FROM nov_income ni, nov_expenses ne;

-- Query 4: Daily spending trend
SELECT
    expense_date,
    SUM(amount) AS daily_total,
    SUM(SUM(amount)) OVER (ORDER BY expense_date) AS running_total
FROM expenses
WHERE expense_date >= '2024-11-01'
GROUP BY expense_date
ORDER BY expense_date;

-- Query 5: Top spending days
SELECT
    expense_date,
    SUM(amount) AS total,
    STRING_AGG(description, ' | ') AS items
FROM expenses
GROUP BY expense_date
ORDER BY total DESC
LIMIT 5;
