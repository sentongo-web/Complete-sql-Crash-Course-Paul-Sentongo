# Chapter 25 — SQL for BI and Dashboards

> *"Every number on a business dashboard started as a SQL query. Understanding the query behind the number is how you understand the business."*

---

## What You Will Learn
- Key metrics (KPIs) and how to calculate them with SQL
- Revenue analysis queries
- Customer analysis: retention, churn, cohorts
- Product performance queries
- Pivot tables in SQL
- Writing SQL for Tableau, Power BI, Metabase, and Superset

---

## Core Business Metrics

### Revenue Metrics

```sql
-- Total revenue this month
SELECT SUM(total_amount) AS monthly_revenue
FROM orders
WHERE status = 'completed'
  AND order_date >= DATE_TRUNC('month', CURRENT_DATE)
  AND order_date < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month';

-- Revenue by month (last 12 months)
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'YYYY-MM') AS month,
    SUM(total_amount)                                   AS revenue,
    COUNT(*)                                            AS order_count,
    ROUND(AVG(total_amount), 0)                         AS avg_order_value
FROM orders
WHERE status = 'completed'
  AND order_date >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);

-- Month-over-month revenue growth
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount) AS revenue
    FROM orders
    WHERE status = 'completed'
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    TO_CHAR(month, 'YYYY-MM') AS month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month)) /
        NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100, 1
    ) AS growth_pct
FROM monthly
ORDER BY month;
```

---

### Customer Metrics

```sql
-- Total customers
SELECT COUNT(*) AS total_customers FROM customers WHERE is_active = TRUE;

-- New customers this month
SELECT COUNT(*) AS new_customers
FROM customers
WHERE created_at >= DATE_TRUNC('month', CURRENT_DATE);

-- Average Revenue Per User (ARPU)
SELECT
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.customer_id), 0) AS arpu
FROM orders o
WHERE o.status = 'completed'
  AND o.order_date >= CURRENT_DATE - INTERVAL '30 days';

-- Customer Lifetime Value (LTV) — average total spend per customer
SELECT
    ROUND(AVG(customer_total), 0) AS avg_ltv
FROM (
    SELECT customer_id, SUM(total_amount) AS customer_total
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
) t;

-- Active customers (placed at least one order in last 90 days)
SELECT COUNT(DISTINCT customer_id) AS active_customers
FROM orders
WHERE order_date >= CURRENT_DATE - INTERVAL '90 days';
```

---

### Product Metrics

```sql
-- Best-selling products (by revenue)
SELECT
    p.product_name,
    cat.category_name,
    SUM(oi.quantity)  AS units_sold,
    SUM(oi.subtotal)  AS revenue,
    ROUND(AVG(oi.unit_price), 0) AS avg_selling_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY p.product_id, p.product_name, cat.category_name
ORDER BY revenue DESC
LIMIT 20;

-- Slow-moving products (no sales in 60 days)
SELECT p.product_id, p.product_name, p.stock_quantity
FROM products p
WHERE p.is_active = TRUE
  AND NOT EXISTS (
    SELECT 1 FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE oi.product_id = p.product_id
      AND o.order_date >= CURRENT_DATE - INTERVAL '60 days'
  )
ORDER BY p.stock_quantity DESC;
```

---

## Cohort Analysis

Cohort analysis groups customers by when they first purchased, then tracks their behavior over time.

```sql
-- Customer cohort: month of first purchase
WITH first_orders AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date)) AS cohort_month
    FROM orders
    GROUP BY customer_id
),
order_months AS (
    SELECT
        o.customer_id,
        DATE_TRUNC('month', o.order_date) AS order_month,
        fo.cohort_month
    FROM orders o
    JOIN first_orders fo ON o.customer_id = fo.customer_id
)
SELECT
    TO_CHAR(cohort_month, 'YYYY-MM') AS cohort,
    EXTRACT(MONTH FROM AGE(order_month, cohort_month)) AS months_since_first,
    COUNT(DISTINCT customer_id) AS customers
FROM order_months
GROUP BY cohort_month, months_since_first
ORDER BY cohort_month, months_since_first;
```

---

## Customer Retention Analysis

```sql
-- Customers who purchased in October but not November (churned)
SELECT COUNT(DISTINCT customer_id) AS churned_customers
FROM orders
WHERE order_date >= '2024-10-01' AND order_date < '2024-11-01'
  AND customer_id NOT IN (
    SELECT DISTINCT customer_id FROM orders
    WHERE order_date >= '2024-11-01' AND order_date < '2024-12-01'
  );

-- Month-over-month retention rate
WITH monthly_buyers AS (
    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', order_date) AS order_month
    FROM orders
),
retained AS (
    SELECT
        curr.order_month,
        COUNT(DISTINCT curr.customer_id) AS buyers_this_month,
        COUNT(DISTINCT prev.customer_id) AS buyers_also_prev_month
    FROM monthly_buyers curr
    LEFT JOIN monthly_buyers prev ON curr.customer_id = prev.customer_id
        AND curr.order_month = prev.order_month + INTERVAL '1 month'
    GROUP BY curr.order_month
)
SELECT
    TO_CHAR(order_month, 'YYYY-MM') AS month,
    buyers_this_month,
    buyers_also_prev_month,
    ROUND(buyers_also_prev_month::DECIMAL / NULLIF(buyers_this_month, 0) * 100, 1) AS retention_rate_pct
FROM retained
ORDER BY order_month;
```

---

## Pivot Tables in SQL

SQL doesn't have a native PIVOT command (except in some databases). Use CASE WHEN to pivot rows to columns.

```sql
-- Revenue by payment method, pivoted into columns
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'YYYY-MM') AS month,
    SUM(CASE WHEN payment_method = 'mobile_money' THEN total_amount ELSE 0 END) AS mobile_money,
    SUM(CASE WHEN payment_method = 'cash'         THEN total_amount ELSE 0 END) AS cash,
    SUM(CASE WHEN payment_method = 'card'         THEN total_amount ELSE 0 END) AS card,
    SUM(total_amount) AS total
FROM orders
WHERE status = 'completed'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);

-- Product count by category and availability (pivot)
SELECT
    category_name,
    COUNT(*) AS total_products,
    SUM(CASE WHEN is_active = TRUE  THEN 1 ELSE 0 END) AS active,
    SUM(CASE WHEN is_active = FALSE THEN 1 ELSE 0 END) AS inactive
FROM products
JOIN categories USING (category_id)
GROUP BY category_name
ORDER BY total_products DESC;
```

---

## Dashboard-Ready Queries

BI tools like Tableau, Power BI, Metabase, and Superset connect directly to your database and run SQL. Write your SQL queries to be BI-friendly:

```sql
-- Flat, wide format works best for most BI tools
SELECT
    o.order_id,
    o.order_date,
    DATE_PART('year',  o.order_date)::INTEGER  AS order_year,
    DATE_PART('month', o.order_date)::INTEGER  AS order_month,
    DATE_PART('dow',   o.order_date)::INTEGER  AS day_of_week,
    o.total_amount,
    o.status,
    o.payment_method,
    c.customer_id,
    c.first_name || ' ' || c.last_name         AS customer_name,
    c.country,
    c.city,
    c.loyalty_points,
    s.store_name,
    s.city                                      AS store_city
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN stores s    ON o.store_id    = s.store_id
WHERE o.status = 'completed';
-- BI tools can then slice this any way they want (filter by country, by year, etc.)
```

---

## Practice Exercises

1. Write a query that shows week-over-week revenue for the last 8 weeks. Include the week start date, revenue, and percentage change from the previous week.
2. Write a query that identifies the top 5 stores by revenue in each month. (Hint: use RANK() OVER (PARTITION BY month ORDER BY revenue DESC))
3. Write a cohort retention table that shows, for each monthly cohort, what percentage of customers made a second purchase within 30, 60, and 90 days.
4. Create a pivot table showing monthly revenue broken down by category (one column per category).

---

## Next: [Chapter 26 — SQL Variants Comparison](../26-sql-variants-comparison/README.md)
