# Chapter 09 — SQL for Analytics

> *"Analytics is not about the past. It's about understanding the past well enough to act better in the present."*

---

## What You Will Learn
- Business KPIs with SQL
- Cohort analysis — customer retention
- Funnel analysis — conversion tracking
- RFM analysis — customer segmentation
- Period-over-period comparisons
- Pivot tables in SQL

---

## The Analytics Mindset

Good SQL analytics answers business questions, not just produces numbers. Before writing a query, ask:

1. **What decision does this answer?** (If none, why are we running it?)
2. **Who is the audience?** (CEO vs data engineer vs ops team want different things)
3. **What time range matters?**
4. **What should we compare against?** (vs last month, vs budget, vs benchmark)

---

## Core Business KPIs

```sql
-- ─── Revenue KPIs ──────────────────────────────────────────
SELECT
    COUNT(DISTINCT order_id)                AS total_orders,
    COUNT(DISTINCT customer_id)             AS unique_customers,
    SUM(total_amount)                       AS gross_revenue,
    SUM(discount_amount)                    AS total_discounts,
    SUM(total_amount - COALESCE(discount_amount,0)) AS net_revenue,
    ROUND(AVG(total_amount), 0)             AS avg_order_value,
    ROUND(SUM(total_amount) /
          COUNT(DISTINCT customer_id), 0)  AS avg_revenue_per_customer
FROM orders
WHERE status = 'completed'
  AND order_date >= DATE_TRUNC('month', CURRENT_DATE);

-- ─── Customer KPIs ─────────────────────────────────────────
WITH customer_orders AS (
    SELECT customer_id, COUNT(*) AS order_count, SUM(total_amount) AS ltv
    FROM orders WHERE status = 'completed'
    GROUP BY customer_id
)
SELECT
    COUNT(*)                            AS total_customers,
    COUNT(*) FILTER (WHERE order_count = 1) AS one_time_buyers,
    COUNT(*) FILTER (WHERE order_count > 1) AS repeat_buyers,
    ROUND(COUNT(*) FILTER (WHERE order_count > 1)::DECIMAL / COUNT(*) * 100, 1) AS repeat_rate_pct,
    ROUND(AVG(ltv), 0)                  AS avg_lifetime_value,
    ROUND(MAX(ltv), 0)                  AS max_lifetime_value
FROM customer_orders;
```

---

## Cohort Analysis — Customer Retention

A cohort is a group of customers who first purchased in the same month. Cohort analysis tracks how many return in subsequent months.

```sql
-- Step 1: Identify each customer's first order month (their cohort)
WITH cohorts AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM orders
    GROUP BY customer_id
),

-- Step 2: For each order, calculate how many months since first purchase
order_months AS (
    SELECT
        o.customer_id,
        c.cohort_month,
        DATE_TRUNC('month', o.order_date) AS order_month,
        EXTRACT(YEAR FROM AGE(
            DATE_TRUNC('month', o.order_date),
            c.cohort_month
        )) * 12 +
        EXTRACT(MONTH FROM AGE(
            DATE_TRUNC('month', o.order_date),
            c.cohort_month
        )) AS months_since_first
    FROM orders o
    JOIN cohorts c ON o.customer_id = c.customer_id
),

-- Step 3: Count distinct customers per cohort per month offset
cohort_retention AS (
    SELECT
        cohort_month,
        months_since_first,
        COUNT(DISTINCT customer_id) AS customers
    FROM order_months
    GROUP BY cohort_month, months_since_first
),

-- Step 4: Get cohort sizes (month 0 = everyone)
cohort_sizes AS (
    SELECT cohort_month, customers AS cohort_size
    FROM cohort_retention
    WHERE months_since_first = 0
)

-- Step 5: Calculate retention percentages
SELECT
    TO_CHAR(cr.cohort_month, 'Mon YYYY') AS cohort,
    cs.cohort_size,
    cr.months_since_first,
    cr.customers,
    ROUND(cr.customers::DECIMAL / cs.cohort_size * 100, 0) AS retention_pct
FROM cohort_retention cr
JOIN cohort_sizes cs ON cr.cohort_month = cs.cohort_month
ORDER BY cr.cohort_month, cr.months_since_first;
```

**How to read the output:**
- Month 0: Always 100% (everyone placed at least one order in their cohort month)
- Month 1: What percentage came back the next month?
- Month 3: Still active three months later?

---

## RFM Analysis — Customer Segmentation

**RFM = Recency + Frequency + Monetary Value**
A powerful way to segment customers without machine learning.

```sql
WITH rfm_base AS (
    SELECT
        customer_id,
        MAX(order_date)::DATE               AS last_order_date,
        COUNT(*)                            AS frequency,
        SUM(total_amount)                   AS monetary
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT
        customer_id,
        last_order_date,
        CURRENT_DATE - last_order_date      AS days_since_last_order,
        frequency,
        monetary,
        -- Score each dimension 1-4 (4 = best)
        NTILE(4) OVER (ORDER BY CURRENT_DATE - last_order_date ASC)  AS r_score,  -- lower days = better
        NTILE(4) OVER (ORDER BY frequency DESC)    AS f_score,
        NTILE(4) OVER (ORDER BY monetary DESC)     AS m_score
    FROM rfm_base
),
rfm_segments AS (
    SELECT
        customer_id,
        r_score, f_score, m_score,
        (r_score + f_score + m_score)::DECIMAL / 3 AS avg_rfm_score,
        CASE
            WHEN r_score = 4 AND f_score >= 3 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 2 THEN 'Loyal Customers'
            WHEN r_score = 4 AND f_score <= 2 THEN 'Recent Customers'
            WHEN r_score >= 3 AND f_score = 1 THEN 'Promising'
            WHEN r_score = 2 AND f_score >= 2 THEN 'At Risk'
            WHEN r_score = 1 AND f_score >= 2 THEN 'Cannot Lose Them'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Hibernating'
            ELSE 'Others'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(avg_rfm_score), 2) AS avg_score
FROM rfm_segments
GROUP BY segment
ORDER BY avg_score DESC;
```

---

## Period-over-Period Comparisons

```sql
-- Month-over-month revenue
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount)               AS revenue
    FROM orders
    WHERE status = 'completed'
    GROUP BY 1
)
SELECT
    TO_CHAR(month, 'Mon YYYY')                                AS month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)                        AS prev_month,
    revenue - LAG(revenue) OVER (ORDER BY month)              AS change,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month)) /
        NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100, 1
    )                                                         AS pct_change
FROM monthly
ORDER BY month;

-- Same-period last year comparison
SELECT
    TO_CHAR(this_month, 'Mon YYYY')  AS period,
    this_revenue,
    last_year_revenue,
    ROUND((this_revenue - last_year_revenue) /
          NULLIF(last_year_revenue, 0) * 100, 1) AS yoy_growth_pct
FROM (
    SELECT
        DATE_TRUNC('month', order_date) AS this_month,
        SUM(total_amount)               AS this_revenue
    FROM orders WHERE status = 'completed'
    GROUP BY 1
) this_year
LEFT JOIN (
    SELECT
        DATE_TRUNC('month', order_date) + INTERVAL '1 year' AS equivalent_month,
        SUM(total_amount) AS last_year_revenue
    FROM orders WHERE status = 'completed'
    GROUP BY 1
) last_year ON this_year.this_month = last_year.equivalent_month
ORDER BY this_month;
```

---

## Pivot Table in SQL (CASE-based)

```sql
-- Monthly revenue by payment method — pivot format
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'Mon YYYY') AS month,
    SUM(CASE WHEN payment_method = 'cash'         THEN total_amount ELSE 0 END) AS cash_revenue,
    SUM(CASE WHEN payment_method = 'mobile_money' THEN total_amount ELSE 0 END) AS mobile_money_revenue,
    SUM(CASE WHEN payment_method = 'card'         THEN total_amount ELSE 0 END) AS card_revenue,
    SUM(total_amount)                                                            AS total
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);
```

---

## Practice Exercises

1. Calculate the repeat purchase rate for each country (% of customers who placed 2+ orders).
2. Build a simple RFM table — show each customer's recency (days since last order), frequency, and total spend. Sort by recency ascending.
3. Write a query showing month-over-month order count growth as a percentage.
4. Create a product category pivot showing how much revenue each category generated in October vs November 2024.
5. Identify "at risk" customers: those who ordered in months 1-3 but haven't ordered in the last 60 days.

*Solutions: [solutions/chapter-09-solutions.sql](../solutions/chapter-09-solutions.sql)*

---

## 👉 Next: [Chapter 10 — SQL for Data Engineering](../10-sql-for-data-engineering/README.md)
