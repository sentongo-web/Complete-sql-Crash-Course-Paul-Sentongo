# Chapter 07 — Window Functions

> *"Window functions let you rank, compare, and calculate running totals without collapsing your rows. GROUP BY gives you one row per group. Window functions give you one row per original row PLUS the calculated insight."*

---

## What You Will Learn
- OVER() — the window function syntax
- ROW_NUMBER, RANK, DENSE_RANK
- LAG and LEAD — compare to previous/next row
- Running totals and moving averages
- PARTITION BY — windows within groups
- NTILE and PERCENT_RANK
- Real analytics use cases

---

## Why Window Functions?

**Problem with GROUP BY:** It collapses rows. You can't see individual rows AND their group summary at the same time.

**Window functions solve this:** They calculate across a set of rows *without* collapsing them.

```sql
-- GROUP BY: 1 row per customer (collapses everything)
SELECT customer_id, SUM(total_amount) AS total
FROM orders GROUP BY customer_id;

-- WINDOW FUNCTION: keeps all order rows but adds the customer total
SELECT
    order_id,
    customer_id,
    total_amount,
    SUM(total_amount) OVER (PARTITION BY customer_id) AS customer_total
FROM orders;
-- Every order row remains, but customer_total shows the sum for THAT customer
```

---

## The OVER() Clause

The `OVER()` clause defines the "window" — which rows to include in the calculation.

```sql
function_name() OVER (
    PARTITION BY column    -- optional: split into groups (like GROUP BY within the window)
    ORDER BY column        -- optional: define order for ranking/running calcs
    ROWS/RANGE ...         -- optional: define frame size
)
```

---

## ROW_NUMBER — Assign Sequential Numbers

```sql
-- Number each order, starting from 1
SELECT
    order_id,
    customer_id,
    order_date,
    total_amount,
    ROW_NUMBER() OVER (ORDER BY order_date) AS row_num
FROM orders;

-- Number orders WITHIN each customer (reset to 1 for each customer)
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS customer_order_num
FROM orders;

-- Practical use: get the MOST RECENT order per customer
WITH numbered AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn
    FROM orders
)
SELECT customer_id, order_id, order_date, total_amount
FROM numbered
WHERE rn = 1;  -- Only keep the first (most recent) per customer
```

---

## RANK and DENSE_RANK

```sql
-- Rank customers by lifetime spending
SELECT
    customer_id,
    SUM(total_amount) AS total_spent,
    RANK()       OVER (ORDER BY SUM(total_amount) DESC) AS rank_with_gaps,
    DENSE_RANK() OVER (ORDER BY SUM(total_amount) DESC) AS rank_no_gaps
FROM orders
GROUP BY customer_id;

-- Difference between RANK and DENSE_RANK:
-- If two people tie for 2nd place:
-- RANK:       1, 2, 2, 4  (skips 3)
-- DENSE_RANK: 1, 2, 2, 3  (no gaps)

-- Rank products within each category by price
SELECT
    cat.category_name,
    p.product_name,
    p.unit_price,
    RANK() OVER (PARTITION BY p.category_id ORDER BY p.unit_price DESC) AS price_rank_in_category
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
ORDER BY cat.category_name, price_rank_in_category;
```

---

## LAG and LEAD — Compare to Other Rows

```sql
-- LAG: look at the PREVIOUS row's value
-- LEAD: look at the NEXT row's value

-- Month-over-month revenue change
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount) AS revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    TO_CHAR(month, 'Mon YYYY') AS month,
    revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    revenue - LAG(revenue) OVER (ORDER BY month) AS change,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month)) /
        NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100, 1
    ) AS pct_change
FROM monthly
ORDER BY month;

-- For each order, show what the customer's previous order amount was
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_amount,
    total_amount - LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS change_from_prev
FROM orders
ORDER BY customer_id, order_date;
```

---

## Running Totals

```sql
-- Cumulative revenue over time
SELECT
    order_date::DATE AS date,
    total_amount,
    SUM(total_amount) OVER (ORDER BY order_date) AS running_total
FROM orders
ORDER BY order_date;

-- Running total per store
SELECT
    store_id,
    order_date::DATE,
    total_amount,
    SUM(total_amount) OVER (
        PARTITION BY store_id
        ORDER BY order_date
    ) AS store_running_total
FROM orders
ORDER BY store_id, order_date;

-- Cumulative percentage of total revenue
SELECT
    order_id,
    customer_id,
    total_amount,
    SUM(total_amount) OVER (ORDER BY total_amount DESC) AS running_total,
    ROUND(
        SUM(total_amount) OVER (ORDER BY total_amount DESC) /
        SUM(total_amount) OVER () * 100, 1
    ) AS cumulative_pct
FROM orders
ORDER BY total_amount DESC;
```

---

## Moving Averages

```sql
-- 3-day moving average of daily revenue
WITH daily AS (
    SELECT
        order_date::DATE AS day,
        SUM(total_amount) AS daily_revenue
    FROM orders
    GROUP BY order_date::DATE
)
SELECT
    day,
    daily_revenue,
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY day
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW  -- 3-day window
    ), 0) AS moving_avg_3day
FROM daily
ORDER BY day;
```

---

## NTILE — Divide into Buckets

```sql
-- Divide customers into 4 quartiles by loyalty points
SELECT
    first_name || ' ' || last_name AS customer,
    loyalty_points,
    NTILE(4) OVER (ORDER BY loyalty_points DESC) AS quartile
    -- 1 = top 25%, 4 = bottom 25%
FROM customers
ORDER BY loyalty_points DESC;

-- PERCENT_RANK: where does each value fall (0 to 1)?
SELECT
    product_name,
    unit_price,
    ROUND(PERCENT_RANK() OVER (ORDER BY unit_price) * 100, 1) AS price_percentile
FROM products
ORDER BY unit_price;
```

---

## Real Analytics Queries

```sql
-- 1. Customer purchase frequency analysis
SELECT
    customer_id,
    order_id,
    order_date,
    total_amount,
    ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS nth_purchase,
    LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order_date,
    LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) - order_date AS days_until_next
FROM orders
ORDER BY customer_id, order_date;

-- 2. Top product per category
WITH ranked AS (
    SELECT
        cat.category_name,
        p.product_name,
        SUM(oi.subtotal) AS revenue,
        RANK() OVER (PARTITION BY p.category_id ORDER BY SUM(oi.subtotal) DESC) AS rk
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    GROUP BY cat.category_id, cat.category_name, p.product_id, p.product_name
)
SELECT category_name, product_name, revenue
FROM ranked
WHERE rk = 1;

-- 3. Identify customers above their country average spending
WITH country_avg AS (
    SELECT c.country, AVG(o.total_amount) AS avg_order
    FROM customers c JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.country
)
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    c.country,
    AVG(o.total_amount) AS their_avg,
    ca.avg_order AS country_avg,
    ROUND(AVG(o.total_amount) - ca.avg_order, 0) AS above_country_avg
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN country_avg ca ON c.country = ca.country
GROUP BY c.customer_id, c.first_name, c.last_name, c.country, ca.avg_order
HAVING AVG(o.total_amount) > ca.avg_order
ORDER BY above_country_avg DESC;
```

---

## Practice Exercises

1. Rank all customers by their total spending (highest = rank 1). Show customer name, total spent, and rank.
2. For each order, show the running total of revenue in date order.
3. Find the most recent order for each customer using ROW_NUMBER.
4. Using LAG, show each customer's current order amount vs their previous order amount.
5. Divide products into 3 price tiers (low/medium/high) using NTILE(3).
6. For each store, show monthly revenue and the previous month's revenue side by side.

*Solutions: [solutions/chapter-07-solutions.sql](../solutions/chapter-07-solutions.sql)*

---

## 👉 Next: [Chapter 08 — Data Cleaning with SQL](../08-data-cleaning-with-sql/README.md)
