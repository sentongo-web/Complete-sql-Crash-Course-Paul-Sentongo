-- ============================================================
-- Solutions: Chapters 06, 07 & 08
-- SQL Made Simple — Paul Sentongo
-- ============================================================

-- ── CHAPTER 06: SUBQUERIES & CTEs ───────────────────────────

-- Exercise 1: Products that cost more than the avg price in their category
SELECT
    p.product_name,
    p.unit_price,
    cat.category_name,
    ROUND(cat_avg.avg_price, 0) AS category_avg_price
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
JOIN (
    SELECT category_id, AVG(unit_price) AS avg_price
    FROM products
    GROUP BY category_id
) AS cat_avg ON p.category_id = cat_avg.category_id
WHERE p.unit_price > cat_avg.avg_price
ORDER BY cat.category_name, p.unit_price DESC;

-- Exercise 2: CTE — top 3 customers by total spending with tier
WITH customer_totals AS (
    SELECT
        customer_id,
        SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
),
customer_tiers AS (
    SELECT
        ct.customer_id,
        ct.total_spent,
        CASE
            WHEN ct.total_spent >= 500000 THEN 'VIP'
            WHEN ct.total_spent >= 200000 THEN 'Gold'
            WHEN ct.total_spent >= 50000  THEN 'Silver'
            ELSE 'Standard'
        END AS tier
    FROM customer_totals ct
)
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    c.country,
    t.total_spent,
    t.tier
FROM customer_tiers t
JOIN customers c ON t.customer_id = c.customer_id
ORDER BY t.total_spent DESC
LIMIT 3;

-- Exercise 3: Stores with revenue above average store revenue (subquery)
SELECT
    s.store_name,
    SUM(o.total_amount) AS store_revenue
FROM stores s
JOIN orders o ON s.store_id = o.store_id
GROUP BY s.store_id, s.store_name
HAVING SUM(o.total_amount) > (
    -- Average store revenue subquery
    SELECT AVG(store_rev)
    FROM (
        SELECT store_id, SUM(total_amount) AS store_rev
        FROM orders
        GROUP BY store_id
    ) AS per_store
)
ORDER BY store_revenue DESC;

-- Exercise 4: NOT EXISTS — customers who never ordered from Store 1
SELECT c.first_name, c.last_name, c.country
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.store_id = 1
)
ORDER BY c.last_name;

-- Exercise 5: CTE for monthly revenue, find months above average
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount)               AS revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
),
avg_revenue AS (
    SELECT AVG(revenue) AS avg_monthly FROM monthly
)
SELECT
    TO_CHAR(m.month, 'Month YYYY') AS month,
    m.revenue,
    ROUND(ar.avg_monthly, 0)       AS avg_monthly,
    m.revenue - ar.avg_monthly     AS above_avg_by
FROM monthly m, avg_revenue ar
WHERE m.revenue > ar.avg_monthly
ORDER BY m.month;


-- ── CHAPTER 07: WINDOW FUNCTIONS ────────────────────────────

-- Exercise 1: Rank customers by total spending
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(o.total_amount)                AS total_spent,
    RANK() OVER (ORDER BY SUM(o.total_amount) DESC) AS spending_rank
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY spending_rank;

-- Exercise 2: Running total of revenue in date order
SELECT
    order_date::DATE             AS date,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM orders
ORDER BY order_date;

-- Exercise 3: Most recent order per customer (ROW_NUMBER)
WITH numbered_orders AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        total_amount,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date DESC
        ) AS rn
    FROM orders
)
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    no.order_id,
    no.order_date::DATE                AS most_recent_order,
    no.total_amount
FROM numbered_orders no
JOIN customers c ON no.customer_id = c.customer_id
WHERE no.rn = 1
ORDER BY no.order_date DESC;

-- Exercise 4: LAG — current vs previous order amount per customer
SELECT
    c.first_name || ' ' || c.last_name  AS customer,
    o.order_id,
    o.order_date::DATE,
    o.total_amount,
    LAG(o.total_amount) OVER (
        PARTITION BY o.customer_id
        ORDER BY o.order_date
    ) AS previous_order_amount,
    o.total_amount - LAG(o.total_amount) OVER (
        PARTITION BY o.customer_id
        ORDER BY o.order_date
    ) AS change_from_previous
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.customer_id, o.order_date;

-- Exercise 5: Products in 3 price tiers with NTILE
SELECT
    product_name,
    unit_price,
    NTILE(3) OVER (ORDER BY unit_price) AS price_tier,
    CASE NTILE(3) OVER (ORDER BY unit_price)
        WHEN 1 THEN 'Low'
        WHEN 2 THEN 'Medium'
        WHEN 3 THEN 'High'
    END AS tier_label
FROM products
ORDER BY unit_price;

-- Exercise 6: Store monthly revenue with previous month side by side
WITH monthly_by_store AS (
    SELECT
        store_id,
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount)               AS revenue
    FROM orders
    GROUP BY store_id, DATE_TRUNC('month', order_date)
)
SELECT
    s.store_name,
    TO_CHAR(m.month, 'Mon YYYY')                              AS month,
    m.revenue,
    LAG(m.revenue) OVER (PARTITION BY m.store_id ORDER BY m.month) AS prev_month,
    m.revenue - LAG(m.revenue) OVER (PARTITION BY m.store_id ORDER BY m.month) AS change
FROM monthly_by_store m
JOIN stores s ON m.store_id = s.store_id
ORDER BY s.store_name, m.month;


-- ── CHAPTER 08: DATA CLEANING ────────────────────────────────

-- Exercise 1: Data quality report for customers table
SELECT
    COUNT(*)                        AS total_customers,
    COUNT(*) - COUNT(email)         AS missing_email,
    COUNT(*) - COUNT(phone)         AS missing_phone,
    COUNT(*) - COUNT(date_of_birth) AS missing_dob,
    COUNT(*) - COUNT(country)       AS missing_country,
    (SELECT COUNT(*)
     FROM (SELECT email FROM customers
           WHERE email IS NOT NULL
           GROUP BY email HAVING COUNT(*) > 1) d)  AS duplicate_emails,
    SUM(CASE WHEN LENGTH(TRIM(first_name)) = 0 THEN 1 ELSE 0 END) AS blank_first_names
FROM customers;

-- Exercise 2: Customers with non-standard phone numbers
-- (Uganda standard: 10 digits starting with 07 or 03, or +256 format)
SELECT customer_id, first_name, last_name, phone
FROM customers
WHERE phone IS NOT NULL
  AND phone !~ '^\+256[0-9]{9}$'
  AND phone !~ '^0[37][0-9]{8}$'
ORDER BY customer_id;

-- Exercise 3: UPDATE to trim and title-case names
-- (Run this as a transaction to be safe)
BEGIN;
UPDATE customers
SET
    first_name = INITCAP(LOWER(TRIM(first_name))),
    last_name  = INITCAP(LOWER(TRIM(last_name)));
-- ROLLBACK;  -- uncomment to undo if testing
COMMIT;

-- Exercise 4: Orders where total_amount doesn't match sum of order_items subtotals
SELECT
    o.order_id,
    o.total_amount                AS recorded_total,
    SUM(oi.subtotal)              AS calculated_total,
    o.total_amount - SUM(oi.subtotal) AS discrepancy
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
HAVING ABS(o.total_amount - SUM(oi.subtotal)) > 0.01   -- allow 1 cent rounding
ORDER BY ABS(o.total_amount - SUM(oi.subtotal)) DESC;

-- Exercise 5: Find and delete duplicate customers (keep most recently created)
-- Step 1: See the duplicates
SELECT email, COUNT(*) AS count
FROM customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- Step 2: Delete older duplicates
WITH ranked AS (
    SELECT customer_id,
           ROW_NUMBER() OVER (
               PARTITION BY email
               ORDER BY created_at DESC  -- keep newest
           ) AS rn
    FROM customers
    WHERE email IS NOT NULL
)
DELETE FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM ranked WHERE rn > 1
);

-- Exercise 6: Cleaned view of products handling NULL cost_price
CREATE OR REPLACE VIEW products_clean AS
SELECT
    product_id,
    product_name,
    category_id,
    COALESCE(cost_price, unit_price * 0.65) AS cost_price,  -- estimate if unknown
    unit_price,
    stock_quantity,
    supplier,
    is_available,
    ROUND(
        (unit_price - COALESCE(cost_price, unit_price * 0.65)) / unit_price * 100,
        1
    ) AS margin_pct
FROM products;

SELECT * FROM products_clean ORDER BY margin_pct DESC;
