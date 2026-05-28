# Chapter 04 — Aggregation & Grouping

> *"Aggregation is how you turn 10,000 individual receipts into a single business insight: 'Total revenue last month was UGX 48,000,000.'"*

---

## What You Will Learn
- COUNT, SUM, AVG, MIN, MAX — all aggregate functions
- GROUP BY — grouping rows into buckets
- HAVING — filtering groups (like WHERE for groups)
- Combining aggregations with JOINs
- Real business KPIs using SQL

---

## Baby-Simple Explanation

Imagine you're a teacher with a class of 40 students and their test scores. You want to know:
- How many students passed? → **COUNT**
- What is the total of all scores? → **SUM**
- What is the class average? → **AVG**
- Who scored lowest? → **MIN**
- Who scored highest? → **MAX**
- What's the average score *per subject*? → **GROUP BY**

These are **aggregation functions** — they take many rows and return one summary value.

---

## The Five Core Aggregate Functions

```sql
-- Sample setup
-- orders table: order_id, customer_id, total_amount, order_date, payment_method

-- COUNT: How many rows?
SELECT COUNT(*) AS total_orders FROM orders;
-- Returns: 61

-- COUNT non-null values only
SELECT COUNT(discount_amount) AS orders_with_discount FROM orders;

-- SUM: Add up all values
SELECT SUM(total_amount) AS total_revenue FROM orders;
-- Returns: 3,847,500 (example)

-- AVG: Calculate the mean
SELECT ROUND(AVG(total_amount), 2) AS avg_order_value FROM orders;

-- MIN: Smallest value
SELECT MIN(total_amount) AS smallest_order FROM orders;

-- MAX: Largest value
SELECT MAX(total_amount) AS largest_order FROM orders;

-- All together at once
SELECT
    COUNT(*)                        AS total_orders,
    SUM(total_amount)               AS total_revenue,
    ROUND(AVG(total_amount), 2)     AS avg_order,
    MIN(total_amount)               AS min_order,
    MAX(total_amount)               AS max_order
FROM orders;
```

---

## GROUP BY — Grouping Into Buckets

**Analogy:** You have 1,000 envelopes, each with a country written on it. GROUP BY sorts them into piles — one pile per country — then lets you count or sum within each pile.

```sql
-- How many customers per country?
SELECT country, COUNT(*) AS customer_count
FROM customers
GROUP BY country
ORDER BY customer_count DESC;

-- Result:
-- country       | customer_count
-- Uganda        | 8
-- Kenya         | 5
-- Ghana         | 3
-- ...

-- Total revenue per store
SELECT store_id, SUM(total_amount) AS store_revenue
FROM orders
GROUP BY store_id
ORDER BY store_revenue DESC;

-- Average order value per payment method
SELECT
    payment_method,
    COUNT(*)                    AS order_count,
    ROUND(AVG(total_amount), 0) AS avg_order_value,
    SUM(total_amount)           AS total
FROM orders
GROUP BY payment_method
ORDER BY total DESC;

-- Orders per month
SELECT
    DATE_TRUNC('month', order_date) AS month,
    COUNT(*) AS orders,
    SUM(total_amount) AS revenue
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

### GROUP BY Rules

```sql
-- RULE: Every column in SELECT must either be:
-- 1. In the GROUP BY clause, OR
-- 2. Inside an aggregate function

-- ❌ WRONG — first_name is not in GROUP BY and not aggregated
SELECT first_name, country, COUNT(*)
FROM customers
GROUP BY country;

-- ✅ CORRECT — first_name is added to GROUP BY
SELECT first_name, country, COUNT(*)
FROM customers
GROUP BY country, first_name;

-- ✅ ALSO CORRECT — first_name is aggregated
SELECT MIN(first_name), country, COUNT(*)
FROM customers
GROUP BY country;
```

---

## HAVING — Filtering Groups

**The difference:**
- `WHERE` filters individual **rows** (before grouping)
- `HAVING` filters **groups** (after grouping)

```sql
-- Countries with more than 2 customers
SELECT country, COUNT(*) AS customer_count
FROM customers
GROUP BY country
HAVING COUNT(*) > 2
ORDER BY customer_count DESC;

-- Payment methods that generated over 500,000 UGX total
SELECT payment_method, SUM(total_amount) AS total
FROM orders
GROUP BY payment_method
HAVING SUM(total_amount) > 500000
ORDER BY total DESC;

-- Products sold more than 5 times (from order_items)
SELECT product_id, SUM(quantity) AS total_sold
FROM order_items
GROUP BY product_id
HAVING SUM(quantity) > 5
ORDER BY total_sold DESC;

-- WHERE + HAVING together (both apply)
-- Filter rows first (WHERE), group, then filter groups (HAVING)
SELECT
    payment_method,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total
FROM orders
WHERE status = 'completed'          -- ← rows filter: only completed orders
GROUP BY payment_method
HAVING COUNT(*) >= 5                -- ← group filter: only methods used 5+ times
ORDER BY total DESC;
```

---

## Real Business Queries

```sql
-- 1. Revenue by store with discount impact
SELECT
    s.store_name,
    COUNT(o.order_id)               AS orders,
    SUM(o.total_amount)             AS gross_revenue,
    SUM(o.discount_amount)          AS total_discounts,
    SUM(o.total_amount - o.discount_amount) AS net_revenue,
    ROUND(AVG(o.total_amount), 0)   AS avg_order
FROM orders o
JOIN stores s ON o.store_id = s.store_id
GROUP BY s.store_id, s.store_name
ORDER BY net_revenue DESC;

-- 2. Top customers by total spending
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    c.country,
    COUNT(o.order_id)       AS total_orders,
    SUM(o.total_amount)     AS lifetime_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.country
ORDER BY lifetime_value DESC
LIMIT 10;

-- 3. Product category revenue analysis
SELECT
    cat.category_name,
    COUNT(DISTINCT oi.order_id)     AS orders_containing,
    SUM(oi.quantity)                AS units_sold,
    SUM(oi.subtotal)                AS category_revenue,
    ROUND(AVG(oi.unit_price), 0)    AS avg_unit_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY category_revenue DESC;

-- 4. Monthly revenue trend
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'Month YYYY') AS month,
    COUNT(*)                    AS orders,
    SUM(total_amount)           AS revenue,
    ROUND(AVG(total_amount), 0) AS avg_order
FROM orders
WHERE status = 'completed'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);

-- 5. Customer loyalty tier analysis
SELECT
    CASE
        WHEN loyalty_points >= 5000 THEN 'Platinum'
        WHEN loyalty_points >= 3000 THEN 'Gold'
        WHEN loyalty_points >= 1000 THEN 'Silver'
        ELSE 'Bronze'
    END AS tier,
    COUNT(*) AS customers,
    ROUND(AVG(loyalty_points), 0) AS avg_points
FROM customers
GROUP BY
    CASE
        WHEN loyalty_points >= 5000 THEN 'Platinum'
        WHEN loyalty_points >= 3000 THEN 'Gold'
        WHEN loyalty_points >= 1000 THEN 'Silver'
        ELSE 'Bronze'
    END
ORDER BY avg_points DESC;
```

---

## COUNT Variations — Important Differences

```sql
-- COUNT(*) — counts every row including NULLs
SELECT COUNT(*) FROM customers;              -- 20

-- COUNT(column) — counts only non-NULL values
SELECT COUNT(email) FROM customers;          -- might be less than 20

-- COUNT(DISTINCT column) — counts unique non-NULL values
SELECT COUNT(DISTINCT country) FROM customers;  -- 7

-- All three in one query
SELECT
    COUNT(*)                 AS total_rows,
    COUNT(email)             AS rows_with_email,
    COUNT(DISTINCT country)  AS unique_countries
FROM customers;
```

---

## Common Mistakes

```sql
-- ❌ Using WHERE to filter aggregates (should be HAVING)
SELECT country, COUNT(*) AS cnt
FROM customers
WHERE COUNT(*) > 2        -- ERROR! Can't use aggregate in WHERE
GROUP BY country;

-- ✅ Use HAVING for aggregate filters
SELECT country, COUNT(*) AS cnt
FROM customers
GROUP BY country
HAVING COUNT(*) > 2;

-- ❌ Forgetting to include non-aggregated columns in GROUP BY
SELECT country, first_name, COUNT(*)  -- first_name not in GROUP BY!
FROM customers
GROUP BY country;

-- ✅ Include all non-aggregated columns
SELECT country, first_name, COUNT(*)
FROM customers
GROUP BY country, first_name;
```

---

## Practice Exercises

1. How many products are in each category? Show category name and count.
2. What is the total revenue, average order value, and count of orders for each payment method?
3. Which customers have placed more than 2 orders? Show their name and order count.
4. Find all countries where the average customer loyalty points exceed 2,500.
5. What are the top 3 best-selling products by total quantity sold?
6. Show revenue by month for October and November 2024.

*Solutions: [solutions/chapter-04-solutions.sql](../solutions/chapter-04-solutions.sql)*

---

## 👉 Next: [Chapter 05 — Joins Made Simple](../05-joins-made-simple/README.md)
