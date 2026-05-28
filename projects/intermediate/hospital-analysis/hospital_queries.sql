-- ============================================================
-- Project: Hospital Appointment Analysis
-- Level: Intermediate
-- Author: Paul Sentongo — SQL Made Simple
-- Dataset: datasets/hospital/
-- ============================================================
-- Business Questions:
-- 1. What is the no-show rate per doctor and department?
-- 2. Which patients have the most appointments?
-- 3. What is the monthly revenue from fees?
-- 4. Which conditions appear most frequently?
-- 5. What are peak appointment hours?
-- ============================================================

-- ─── Q1: No-show rate by doctor ────────────────────────────
SELECT
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialization,
    COUNT(*)                                                 AS total_appointments,
    SUM(CASE WHEN a.status = 'no_show' THEN 1 ELSE 0 END)   AS no_shows,
    SUM(CASE WHEN a.status = 'completed' THEN 1 ELSE 0 END)  AS completed,
    ROUND(
        SUM(CASE WHEN a.status = 'no_show' THEN 1 ELSE 0 END)::DECIMAL /
        NULLIF(COUNT(*), 0) * 100, 1
    ) AS no_show_rate_pct
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization
ORDER BY no_show_rate_pct DESC;

-- ─── Q2: No-show rate by department ────────────────────────
SELECT
    dep.department_name,
    COUNT(*)                                                 AS total_appointments,
    SUM(CASE WHEN a.status = 'no_show' THEN 1 ELSE 0 END)   AS no_shows,
    ROUND(
        SUM(CASE WHEN a.status = 'no_show' THEN 1 ELSE 0 END)::DECIMAL /
        NULLIF(COUNT(*), 0) * 100, 1
    ) AS no_show_pct
FROM appointments a
JOIN departments dep ON a.department_id = dep.department_id
GROUP BY dep.department_id, dep.department_name
ORDER BY no_show_pct DESC;

-- ─── Q3: Patients with most appointments (frequent visitors) 
SELECT
    p.first_name || ' ' || p.last_name AS patient_name,
    p.district,
    COUNT(a.appointment_id)            AS visit_count,
    SUM(a.fee_charged)                 AS total_fees_paid,
    MIN(a.appointment_date::DATE)      AS first_visit,
    MAX(a.appointment_date::DATE)      AS last_visit,
    ARRAY_AGG(DISTINCT a.status)       AS statuses
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.first_name, p.last_name, p.district
ORDER BY visit_count DESC;

-- ─── Q4: Monthly revenue from appointment fees ─────────────
SELECT
    TO_CHAR(DATE_TRUNC('month', appointment_date), 'Month YYYY') AS month,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN status = 'no_show'   THEN 1 ELSE 0 END) AS no_shows,
    SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled,
    COALESCE(SUM(fee_charged), 0) AS revenue_collected,
    -- Estimated lost revenue from no-shows (using avg fee)
    SUM(CASE WHEN status = 'no_show' THEN 1 ELSE 0 END) *
    ROUND(AVG(fee_charged) FILTER (WHERE status = 'completed'), 0) AS estimated_lost_revenue
FROM appointments
GROUP BY DATE_TRUNC('month', appointment_date)
ORDER BY DATE_TRUNC('month', appointment_date);

-- ─── Q5: Most common diagnoses ─────────────────────────────
SELECT
    diagnosis_name,
    icd_code,
    COUNT(*) AS cases,
    severity,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_total
FROM diagnoses
GROUP BY diagnosis_name, icd_code, severity
ORDER BY cases DESC;

-- ─── Q6: Doctor workload comparison ────────────────────────
WITH doctor_stats AS (
    SELECT
        d.doctor_id,
        d.first_name || ' ' || d.last_name AS doctor_name,
        d.specialization,
        COUNT(a.appointment_id) AS appointments,
        SUM(a.fee_charged) AS total_fees
    FROM doctors d
    LEFT JOIN appointments a ON d.doctor_id = a.doctor_id
    GROUP BY d.doctor_id, d.first_name, d.last_name, d.specialization
)
SELECT
    doctor_name,
    specialization,
    appointments,
    total_fees,
    RANK() OVER (ORDER BY appointments DESC) AS workload_rank,
    RANK() OVER (ORDER BY total_fees DESC)   AS revenue_rank
FROM doctor_stats
ORDER BY workload_rank;

-- ─── Q7: Patients who haven't returned in 60+ days ─────────
SELECT
    p.first_name || ' ' || p.last_name AS patient_name,
    p.phone,
    p.district,
    MAX(a.appointment_date)::DATE AS last_visit,
    NOW()::DATE - MAX(a.appointment_date)::DATE AS days_since_last_visit
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
WHERE a.status = 'completed'
GROUP BY p.patient_id, p.first_name, p.last_name, p.phone, p.district
HAVING NOW()::DATE - MAX(a.appointment_date)::DATE > 60
ORDER BY days_since_last_visit DESC;
