-- ============================================================
-- Project: Banking Fraud Detection & Transaction Analysis
-- Level: Intermediate
-- Author: Paul Sentongo — SQL Made Simple
-- Dataset: datasets/banking/
-- ============================================================
-- Business Questions:
-- 1. What transaction patterns are anomalous?
-- 2. Which accounts have suspicious activity?
-- 3. What is transaction volume by channel and time?
-- 4. Customer account health summary
-- 5. Fraud flag analysis
-- ============================================================

-- ─── Q1: Transaction summary by channel ────────────────────
SELECT
    channel,
    COUNT(*)                        AS total_transactions,
    SUM(amount)                     AS total_volume,
    ROUND(AVG(amount), 0)           AS avg_transaction,
    MIN(amount)                     AS min_amount,
    MAX(amount)                     AS max_amount
FROM transactions
GROUP BY channel
ORDER BY total_volume DESC;

-- ─── Q2: Hourly transaction pattern (when do people transact?)
SELECT
    EXTRACT(HOUR FROM created_at)   AS hour_of_day,
    COUNT(*)                        AS transaction_count,
    SUM(amount)                     AS total_volume,
    -- Flag suspicious hours (midnight to 5am)
    CASE
        WHEN EXTRACT(HOUR FROM created_at) BETWEEN 0 AND 5 THEN 'SUSPICIOUS HOURS'
        WHEN EXTRACT(HOUR FROM created_at) BETWEEN 6 AND 9 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM created_at) BETWEEN 10 AND 16 THEN 'Business Hours'
        ELSE 'Evening'
    END AS time_period
FROM transactions
GROUP BY EXTRACT(HOUR FROM created_at)
ORDER BY hour_of_day;

-- ─── Q3: Accounts with transactions at unusual hours ────────
SELECT
    a.account_number,
    bc.first_name || ' ' || bc.last_name AS customer_name,
    t.transaction_type,
    t.amount,
    t.channel,
    TO_CHAR(t.created_at, 'YYYY-MM-DD HH24:MI') AS txn_time,
    EXTRACT(HOUR FROM t.created_at)              AS hour
FROM transactions t
JOIN accounts a    ON t.account_id    = a.account_id
JOIN bank_customers bc ON a.customer_id = bc.customer_id
WHERE EXTRACT(HOUR FROM t.created_at) BETWEEN 0 AND 5
ORDER BY t.created_at;

-- ─── Q4: Large transactions (over 5M UGX) ──────────────────
SELECT
    a.account_number,
    bc.first_name || ' ' || bc.last_name AS customer_name,
    t.transaction_type,
    t.amount,
    t.balance_after,
    t.channel,
    t.description,
    TO_CHAR(t.created_at, 'YYYY-MM-DD HH24:MI') AS txn_time
FROM transactions t
JOIN accounts a    ON t.account_id    = a.account_id
JOIN bank_customers bc ON a.customer_id = bc.customer_id
WHERE t.amount > 5000000
ORDER BY t.amount DESC;

-- ─── Q5: Account transaction summary with velocity ──────────
WITH account_stats AS (
    SELECT
        account_id,
        COUNT(*)                                            AS txn_count,
        SUM(amount)                                         AS total_volume,
        MAX(amount)                                         AS largest_txn,
        AVG(amount)                                         AS avg_txn,
        SUM(CASE WHEN EXTRACT(HOUR FROM created_at) BETWEEN 0 AND 5
                 THEN 1 ELSE 0 END)                         AS late_night_txns,
        MAX(created_at) - MIN(created_at)                   AS activity_span
    FROM transactions
    GROUP BY account_id
)
SELECT
    a.account_number,
    a.account_type,
    bc.first_name || ' ' || bc.last_name                AS customer_name,
    s.txn_count,
    s.total_volume,
    ROUND(s.avg_txn, 0)                                 AS avg_txn,
    s.largest_txn,
    s.late_night_txns,
    CASE
        WHEN s.late_night_txns > 0 THEN 'HIGH RISK'
        WHEN s.largest_txn > 10000000 THEN 'ELEVATED RISK'
        WHEN s.txn_count > 20 THEN 'REVIEW'
        ELSE 'Normal'
    END AS risk_assessment
FROM account_stats s
JOIN accounts a          ON s.account_id   = a.account_id
JOIN bank_customers bc   ON a.customer_id  = bc.customer_id
ORDER BY s.late_night_txns DESC, s.largest_txn DESC;

-- ─── Q6: Flagged transactions with full details ─────────────
SELECT
    ff.flag_id,
    ff.risk_score,
    a.account_number,
    bc.first_name || ' ' || bc.last_name    AS customer_name,
    bc.district,
    t.transaction_type,
    t.amount,
    t.channel,
    t.description,
    TO_CHAR(t.created_at, 'YYYY-MM-DD HH24:MI')  AS txn_time,
    ff.flag_reason,
    CASE
        WHEN ff.risk_score >= 85 THEN 'CRITICAL'
        WHEN ff.risk_score >= 70 THEN 'HIGH'
        ELSE 'MEDIUM'
    END AS severity
FROM fraud_flags ff
JOIN transactions t     ON ff.transaction_id = t.transaction_id
JOIN accounts a         ON ff.account_id     = a.account_id
JOIN bank_customers bc  ON a.customer_id     = bc.customer_id
ORDER BY ff.risk_score DESC;

-- ─── Q7: Daily transaction volume trend ─────────────────────
SELECT
    created_at::DATE                AS day,
    COUNT(*)                        AS transactions,
    SUM(amount)                     AS volume,
    SUM(CASE WHEN transaction_type = 'deposit'    THEN amount ELSE 0 END) AS deposits,
    SUM(CASE WHEN transaction_type = 'withdrawal' THEN amount ELSE 0 END) AS withdrawals,
    SUM(CASE WHEN transaction_type = 'transfer'   THEN amount ELSE 0 END) AS transfers,
    SUM(CASE WHEN transaction_type = 'payment'    THEN amount ELSE 0 END) AS payments
FROM transactions
GROUP BY created_at::DATE
ORDER BY day;

-- ─── Q8: Branch performance by customer registrations ───────
SELECT
    br.branch_name,
    br.city,
    br.country,
    COUNT(DISTINCT a.customer_id)   AS unique_customers,
    COUNT(a.account_id)             AS total_accounts,
    SUM(a.balance)                  AS total_deposits
FROM branches br
LEFT JOIN accounts a ON br.branch_id = a.branch_id
GROUP BY br.branch_id, br.branch_name, br.city, br.country
ORDER BY total_deposits DESC;
