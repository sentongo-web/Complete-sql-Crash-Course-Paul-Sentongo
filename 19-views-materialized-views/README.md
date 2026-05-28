# Chapter 19 — Views and Materialized Views

> *"A view is a saved SELECT query with a name. You query it like a table. A materialized view is the same, but the result is stored on disk — so it's instant to read, but needs to be refreshed when data changes."*

---

## What You Will Learn
- What a view is and how to create one
- Why views are useful
- Updatable views
- Materialized views — when and why to use them
- Refreshing materialized views
- View vs CTE vs Temp Table — which to use

---

## Views — Named SELECT Queries

A view is a stored SELECT query. When you query a view, the database runs the underlying SELECT.

```sql
-- Create a view: customer order summary
CREATE VIEW customer_summary AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.country,
    COUNT(o.order_id)               AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS lifetime_value,
    MAX(o.order_date)                AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.country;

-- Query the view like a table
SELECT * FROM customer_summary ORDER BY lifetime_value DESC;

SELECT * FROM customer_summary WHERE country = 'Uganda';

SELECT country, SUM(lifetime_value) AS country_revenue
FROM customer_summary
GROUP BY country;
```

---

## Why Use Views?

**1. Simplify complex queries** — write the JOIN once, reference it everywhere

```sql
-- Without view: every analyst writes this 6-table join every time
SELECT o.order_id, c.first_name, p.product_name, cat.category_name, oi.quantity, oi.subtotal
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id;

-- With a view: one line
SELECT * FROM order_details;
```

**2. Security** — expose only the columns users need, hide sensitive data

```sql
-- Customers view without password hashes or financial details
CREATE VIEW public_customers AS
SELECT customer_id, first_name, last_name, city, country, loyalty_points
FROM customers
WHERE is_active = TRUE;

-- Grant access to the view but not the underlying table
GRANT SELECT ON public_customers TO analytics_user;
REVOKE SELECT ON customers FROM analytics_user;
```

**3. Consistency** — business logic in one place, not duplicated across queries

```sql
-- Loyalty tier logic defined once in a view
CREATE VIEW customers_with_tier AS
SELECT
    *,
    CASE
        WHEN loyalty_points >= 5000 THEN 'Platinum'
        WHEN loyalty_points >= 3000 THEN 'Gold'
        WHEN loyalty_points >= 1000 THEN 'Silver'
        ELSE 'Bronze'
    END AS tier
FROM customers;
```

---

## Creating and Managing Views

```sql
-- Create
CREATE VIEW monthly_revenue AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS revenue
FROM orders
WHERE status = 'completed'
GROUP BY DATE_TRUNC('month', order_date);

-- Replace (update an existing view without dropping it)
CREATE OR REPLACE VIEW monthly_revenue AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    COUNT(*) AS order_count,
    SUM(total_amount) AS revenue,
    AVG(total_amount) AS avg_order  -- added column
FROM orders
WHERE status = 'completed'
GROUP BY DATE_TRUNC('month', order_date);

-- Drop
DROP VIEW IF EXISTS monthly_revenue;

-- List all views in PostgreSQL
SELECT table_name FROM information_schema.views WHERE table_schema = 'public';
```

---

## Updatable Views

Simple views can be updated — changes go through to the underlying table.

```sql
-- A simple view (updatable — no aggregation, no JOINs, one base table)
CREATE VIEW active_customers AS
SELECT customer_id, first_name, last_name, email, country
FROM customers
WHERE is_active = TRUE;

-- Update through the view
UPDATE active_customers
SET city = 'Entebbe'
WHERE customer_id = 5;
-- This updates the customers table directly

-- Insert through the view
INSERT INTO active_customers (first_name, last_name, email, country)
VALUES ('Amina', 'Nalwanga', 'amina@email.com', 'Uganda');
-- is_active defaults to TRUE (from the base table), so the row appears in the view
```

Complex views (with JOINs, aggregations, DISTINCT, UNION) are not updatable.

---

## Materialized Views

A materialized view stores the query result on disk. Querying it is instant — no computation needed. The tradeoff: you must refresh it when the data changes.

```sql
-- Create a materialized view (result is stored on disk immediately)
CREATE MATERIALIZED VIEW category_sales_summary AS
SELECT
    cat.category_id,
    cat.category_name,
    COUNT(DISTINCT oi.order_id)     AS orders_count,
    SUM(oi.quantity)                AS units_sold,
    SUM(oi.subtotal)                AS total_revenue,
    ROUND(AVG(oi.unit_price), 2)    AS avg_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name;

-- This query is instant — reads cached data from disk
SELECT * FROM category_sales_summary ORDER BY total_revenue DESC;

-- Refresh the materialized view (re-runs the query and updates stored data)
REFRESH MATERIALIZED VIEW category_sales_summary;

-- Refresh without locking (allows reads during refresh — needs unique index)
CREATE UNIQUE INDEX ON category_sales_summary (category_id);
REFRESH MATERIALIZED VIEW CONCURRENTLY category_sales_summary;
```

---

## When to Use Each

| Tool | When to Use |
|---|---|
| View | Complex query used by many queries; security filtering; business logic encapsulation |
| Materialized view | Expensive aggregation queried frequently; dashboard data; hourly/daily snapshots |
| CTE | One-time use within a single query; improve readability |
| Temp table | Complex multi-step operations within a session; intermediate results |

```sql
-- VIEW: the full order details join — queried constantly
CREATE VIEW order_details AS
SELECT o.*, c.first_name, c.last_name, s.store_name ...
FROM orders o JOIN customers c ... JOIN stores s ...;

-- MATERIALIZED VIEW: monthly revenue dashboard — queried every second, refreshed hourly
CREATE MATERIALIZED VIEW monthly_revenue_summary AS
SELECT date_trunc('month', order_date), sum(total_amount) FROM orders ...;
-- REFRESH MATERIALIZED VIEW monthly_revenue_summary;  -- run every hour via cron

-- CTE: one-off analytics query
WITH top_customers AS (
    SELECT customer_id, SUM(total_amount) AS total FROM orders GROUP BY customer_id
)
SELECT * FROM top_customers WHERE total > 100000;

-- TEMP TABLE: complex ETL step
CREATE TEMP TABLE cleaned_orders AS SELECT ... FROM stg_orders WHERE ...;
CREATE INDEX ON cleaned_orders (customer_id);
INSERT INTO orders SELECT * FROM cleaned_orders;
```

---

## Practice Exercises

1. Create a view called `product_performance` that shows: product_id, product_name, category_name, units_sold (from order_items), total_revenue, and average_unit_price for all products.
2. Create a materialized view called `daily_store_revenue` with: store_id, store_name, date, order_count, and revenue. Write the REFRESH command.
3. Why can't you update this view?
   ```sql
   CREATE VIEW sales_by_country AS
   SELECT country, SUM(total_amount) AS total FROM orders o
   JOIN customers c ON o.customer_id = c.customer_id
   GROUP BY country;
   ```
4. A dashboard that 1,000 users view simultaneously is powered by a complex 8-table JOIN query. The data is updated once per hour. Should you use a view or a materialized view? Explain.

---

## Next: [Chapter 20 — Partitioning and Sharding](../20-partitioning-sharding/README.md)
