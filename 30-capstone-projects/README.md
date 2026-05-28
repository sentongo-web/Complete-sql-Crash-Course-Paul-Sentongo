# Chapter 30 — Capstone Projects

These are end-to-end projects you can build, document, and add to your portfolio. Each project uses real-world scenarios and requires applying skills from across this course.

Work through at least one project completely before your first SQL interview. Doing it once, end to end, is worth more than reading twenty chapters.

---

## Project 1: Retail Analytics Dashboard

**What you build:** A complete analytics layer for the retail store dataset.

**Skills:** Aggregation, window functions, CTEs, views, materialized views

**Deliverable:** A set of SQL views that a BI tool could connect to directly.

```sql
-- Step 1: Create the core views

-- Daily revenue summary
CREATE OR REPLACE VIEW v_daily_revenue AS
SELECT
    order_date::DATE AS day,
    COUNT(*)         AS order_count,
    SUM(total_amount) AS revenue,
    AVG(total_amount) AS avg_order
FROM orders
WHERE status = 'completed'
GROUP BY order_date::DATE;

-- Customer lifetime value
CREATE OR REPLACE VIEW v_customer_ltv AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS name,
    c.country,
    c.city,
    COUNT(o.order_id)        AS total_orders,
    SUM(o.total_amount)      AS lifetime_value,
    AVG(o.total_amount)      AS avg_order_value,
    MIN(o.order_date)        AS first_order,
    MAX(o.order_date)        AS last_order,
    CURRENT_DATE - MAX(o.order_date)::DATE AS days_since_last_order,
    CASE
        WHEN MAX(o.order_date)::DATE >= CURRENT_DATE - 30 THEN 'Active'
        WHEN MAX(o.order_date)::DATE >= CURRENT_DATE - 90 THEN 'At Risk'
        ELSE 'Churned'
    END AS customer_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.country, c.city;

-- Product performance
CREATE OR REPLACE VIEW v_product_performance AS
SELECT
    p.product_id,
    p.product_name,
    cat.category_name,
    SUM(oi.quantity)   AS units_sold,
    SUM(oi.subtotal)   AS revenue,
    AVG(oi.unit_price) AS avg_selling_price,
    p.stock_quantity   AS current_stock
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN categories cat ON p.category_id = cat.category_id
GROUP BY p.product_id, p.product_name, cat.category_name, p.stock_quantity;

-- Step 2: Create materialized views for dashboards
CREATE MATERIALIZED VIEW mv_monthly_summary AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    COUNT(*)                              AS orders,
    COUNT(DISTINCT customer_id)           AS unique_customers,
    SUM(total_amount)                     AS revenue,
    SUM(total_amount) / COUNT(DISTINCT customer_id) AS revenue_per_customer
FROM orders
WHERE status = 'completed'
GROUP BY DATE_TRUNC('month', order_date);

CREATE UNIQUE INDEX ON mv_monthly_summary (month);

-- Step 3: Write the 10 most important business questions as queries
-- Example: What are the top 5 products by revenue in each category this month?
WITH ranked AS (
    SELECT
        cat.category_name,
        p.product_name,
        SUM(oi.subtotal) AS revenue,
        RANK() OVER (PARTITION BY p.category_id ORDER BY SUM(oi.subtotal) DESC) AS rk
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.order_date >= DATE_TRUNC('month', CURRENT_DATE)
    GROUP BY cat.category_id, cat.category_name, p.product_id, p.product_name
)
SELECT category_name, product_name, revenue
FROM ranked
WHERE rk <= 5
ORDER BY category_name, revenue DESC;
```

---

## Project 2: Hospital Appointment Analysis

**What you build:** A reporting system for a hospital's appointment data.

**Skills:** JOINs, aggregation, date functions, window functions, data cleaning

**Deliverable:** A set of queries answering key operational questions.

```sql
-- Using the hospital dataset

-- No-show rate by doctor
SELECT
    d.first_name || ' ' || d.last_name AS doctor,
    d.specialty,
    COUNT(*)                            AS total_appointments,
    SUM(CASE WHEN a.status = 'no_show' THEN 1 ELSE 0 END) AS no_shows,
    ROUND(
        SUM(CASE WHEN a.status = 'no_show' THEN 1 ELSE 0 END)::DECIMAL /
        COUNT(*) * 100, 1
    ) AS no_show_rate_pct
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialty
ORDER BY no_show_rate_pct DESC;

-- Average wait time by appointment type
SELECT
    appointment_type,
    ROUND(AVG(EXTRACT(EPOCH FROM (actual_start - scheduled_time)) / 60), 0) AS avg_wait_minutes,
    COUNT(*) AS total,
    ROUND(PERCENTILE_CONT(0.9) WITHIN GROUP (
        ORDER BY EXTRACT(EPOCH FROM (actual_start - scheduled_time)) / 60
    ), 0) AS p90_wait_minutes
FROM appointments
WHERE actual_start IS NOT NULL
GROUP BY appointment_type
ORDER BY avg_wait_minutes DESC;

-- Patients who have visited 5+ times in the last year
SELECT
    p.patient_id,
    p.first_name || ' ' || p.last_name AS patient,
    COUNT(*) AS visit_count,
    MAX(a.scheduled_time) AS last_visit
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.scheduled_time >= CURRENT_DATE - INTERVAL '1 year'
  AND a.status = 'completed'
GROUP BY p.patient_id, p.first_name, p.last_name
HAVING COUNT(*) >= 5
ORDER BY visit_count DESC;
```

---

## Project 3: Banking Transaction Analysis

**What you build:** A fraud detection and account analysis system.

**Skills:** Window functions, aggregation, self-joins, date math

**Deliverable:** Fraud detection queries and customer behavior analysis.

```sql
-- Using the banking dataset

-- Suspicious transaction pattern: large amounts late at night
SELECT
    t.transaction_id,
    t.account_id,
    t.amount,
    t.transaction_time,
    EXTRACT(HOUR FROM t.transaction_time) AS hour
FROM transactions t
WHERE t.amount > 5000000
  AND EXTRACT(HOUR FROM t.transaction_time) BETWEEN 0 AND 4
ORDER BY t.amount DESC;

-- Rapid successive withdrawals (potential fraud)
SELECT
    account_id,
    transaction_id,
    amount,
    transaction_time,
    LAG(transaction_time) OVER (PARTITION BY account_id ORDER BY transaction_time) AS prev_tx_time,
    EXTRACT(EPOCH FROM (transaction_time - LAG(transaction_time) OVER (
        PARTITION BY account_id ORDER BY transaction_time
    ))) / 60 AS minutes_since_last_tx
FROM transactions
WHERE transaction_type = 'withdrawal'
HAVING EXTRACT(EPOCH FROM (transaction_time - LAG(transaction_time) OVER (
    PARTITION BY account_id ORDER BY transaction_time
))) / 60 < 5   -- less than 5 minutes between withdrawals
ORDER BY account_id, transaction_time;

-- Monthly account balance trend
SELECT
    account_id,
    DATE_TRUNC('month', transaction_time)::DATE AS month,
    SUM(CASE WHEN transaction_type = 'deposit' THEN amount ELSE 0 END) AS deposits,
    SUM(CASE WHEN transaction_type = 'withdrawal' THEN amount ELSE 0 END) AS withdrawals,
    SUM(CASE WHEN transaction_type = 'deposit' THEN amount ELSE -amount END) AS net_flow
FROM transactions
GROUP BY account_id, DATE_TRUNC('month', transaction_time)
ORDER BY account_id, month;
```

---

## Project 4: Personal Finance Tracker (Build From Scratch)

**What you build:** A simple personal finance database and reporting queries.

**Skills:** Schema design, CRUD operations, aggregation, window functions

**Deliverable:** Working schema + 10 useful personal finance queries.

```sql
-- Step 1: Design and create the schema
CREATE TABLE accounts (
    account_id   SERIAL PRIMARY KEY,
    account_name VARCHAR(100) NOT NULL,   -- 'Stanbic Savings', 'MTN Mobile Money'
    account_type VARCHAR(50) NOT NULL,    -- 'bank', 'mobile_money', 'cash'
    currency     CHAR(3) DEFAULT 'UGX',
    balance      DECIMAL(15,2) DEFAULT 0
);

CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    type          VARCHAR(20) NOT NULL    -- 'income' or 'expense'
);

CREATE TABLE transactions (
    tx_id         SERIAL PRIMARY KEY,
    account_id    INTEGER REFERENCES accounts(account_id),
    category_id   INTEGER REFERENCES categories(category_id),
    amount        DECIMAL(12,2) NOT NULL,
    tx_type       VARCHAR(20) NOT NULL,   -- 'income' or 'expense'
    description   TEXT,
    tx_date       DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at    TIMESTAMP DEFAULT NOW()
);

-- Step 2: Load sample data
INSERT INTO categories (name, type) VALUES
    ('Salary', 'income'), ('Freelance', 'income'), ('Business', 'income'),
    ('Rent', 'expense'), ('Food', 'expense'), ('Transport', 'expense'),
    ('Utilities', 'expense'), ('School Fees', 'expense'), ('Entertainment', 'expense'),
    ('Medical', 'expense'), ('Savings Transfer', 'expense');

-- Step 3: Write the analysis queries

-- Monthly income vs expenses
SELECT
    DATE_TRUNC('month', tx_date)::DATE AS month,
    SUM(CASE WHEN tx_type = 'income'  THEN amount ELSE 0 END) AS income,
    SUM(CASE WHEN tx_type = 'expense' THEN amount ELSE 0 END) AS expenses,
    SUM(CASE WHEN tx_type = 'income'  THEN amount ELSE -amount END) AS net_savings
FROM transactions
GROUP BY DATE_TRUNC('month', tx_date)
ORDER BY month;

-- Top spending categories this month
SELECT cat.name, SUM(t.amount) AS total_spent
FROM transactions t
JOIN categories cat ON t.category_id = cat.category_id
WHERE t.tx_type = 'expense'
  AND t.tx_date >= DATE_TRUNC('month', CURRENT_DATE)
GROUP BY cat.name
ORDER BY total_spent DESC;
```

---

## Project 5: E-commerce Customer Segmentation

**What you build:** Customer segmentation using RFM analysis (Recency, Frequency, Monetary).

**Skills:** Window functions, CTEs, CASE WHEN, advanced aggregation

**Deliverable:** Customer segments with SQL + recommendations.

```sql
-- RFM Analysis: score customers on Recency, Frequency, Monetary value

WITH rfm_raw AS (
    SELECT
        customer_id,
        MAX(order_date)::DATE                               AS last_order_date,
        COUNT(*)                                            AS order_count,
        SUM(total_amount)                                   AS total_spent,
        CURRENT_DATE - MAX(order_date)::DATE                AS recency_days
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
rfm_scored AS (
    SELECT
        customer_id,
        last_order_date,
        order_count,
        total_spent,
        recency_days,
        NTILE(5) OVER (ORDER BY recency_days ASC)   AS r_score,  -- 5 = most recent
        NTILE(5) OVER (ORDER BY order_count ASC)    AS f_score,  -- 5 = most frequent
        NTILE(5) OVER (ORDER BY total_spent ASC)    AS m_score   -- 5 = highest spend
    FROM rfm_raw
)
SELECT
    rfm_scored.*,
    r_score + f_score + m_score AS rfm_total,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'Recent Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
        ELSE 'Potential Loyalists'
    END AS segment
FROM rfm_scored
ORDER BY rfm_total DESC;

-- Segment summary
SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(total_spent), 0) AS avg_lifetime_value,
    ROUND(AVG(recency_days), 0) AS avg_days_since_last_order,
    ROUND(AVG(order_count), 1) AS avg_orders
FROM (
    -- embed the rfm_scored CTE result here
    SELECT *, CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'Recent Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
        ELSE 'Potential Loyalists'
    END AS segment
    FROM rfm_scored
) segmented
GROUP BY segment
ORDER BY avg_lifetime_value DESC;
```

---

## Completing a Project

For each project, your final deliverable should include:

1. **Schema** — CREATE TABLE statements with comments explaining design decisions
2. **Sample data** — enough rows to make all queries return meaningful results
3. **Core queries** — the 10-15 most important questions the data can answer
4. **README** — plain English description of what the project does and how to run it

A GitHub repository with these four things is something you can show in an interview.

---

## You have completed the course.

You now understand SQL from the most basic SELECT to window functions, query optimization, transactions, and cloud databases. The next step is to practice on real data, build a project, and apply what you have learned.

The best SQL skill comes from writing queries against real problems, not from reading. Go build something.
