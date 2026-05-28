-- ============================================================
-- Solutions: Chapters 03, 04 & 05
-- SQL Made Simple — Paul Sentongo
-- Dataset: Retail Store (Sentongo Mart)
-- ============================================================

-- ── CHAPTER 03: FILTERING & SORTING ─────────────────────────

-- Exercise 1: Products containing "Flour" OR "Rice"
SELECT product_name, unit_price, category_id
FROM products
WHERE product_name ILIKE '%Flour%'
   OR product_name ILIKE '%Rice%'
ORDER BY product_name;

-- Exercise 2: Orders between Aug 1 and Oct 31, 2024
SELECT order_id, order_date, total_amount, payment_method
FROM orders
WHERE order_date >= '2024-08-01'
  AND order_date < '2024-11-01'
ORDER BY order_date;

-- Exercise 3: Customers with loyalty_points NOT between 1000-3000
SELECT first_name, last_name, loyalty_points
FROM customers
WHERE loyalty_points NOT BETWEEN 1000 AND 3000
ORDER BY loyalty_points DESC;

-- Exercise 4: Top 3 most expensive products in category 4 (Cooking Essentials)
SELECT product_name, unit_price
FROM products
WHERE category_id = 4
ORDER BY unit_price DESC
LIMIT 3;

-- Exercise 5: Unilever products NOT in Household category
SELECT product_name, supplier, category_id, unit_price
FROM products
WHERE supplier ILIKE '%Unilever%'
  AND category_id != (
      SELECT category_id FROM categories WHERE category_name = 'Household'
  )
ORDER BY product_name;

-- Exercise 6: Customers sorted by country A-Z then loyalty_points highest first
SELECT first_name, last_name, country, loyalty_points
FROM customers
ORDER BY country ASC, loyalty_points DESC;


-- ── CHAPTER 04: AGGREGATION & GROUPING ───────────────────────

-- Exercise 1: Products per category
SELECT
    cat.category_name,
    COUNT(p.product_id) AS product_count
FROM categories cat
LEFT JOIN products p ON cat.category_id = p.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY product_count DESC;

-- Exercise 2: Revenue, avg order value, and count per payment method
SELECT
    payment_method,
    COUNT(*)                        AS order_count,
    ROUND(AVG(total_amount), 0)     AS avg_order_value,
    SUM(total_amount)               AS total_revenue
FROM orders
GROUP BY payment_method
ORDER BY total_revenue DESC;

-- Exercise 3: Customers with more than 2 orders
SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(o.order_id)                  AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 2
ORDER BY order_count DESC;

-- Exercise 4: Countries where average loyalty_points > 2500
SELECT
    country,
    COUNT(*)                            AS customers,
    ROUND(AVG(loyalty_points), 0)       AS avg_loyalty_points
FROM customers
GROUP BY country
HAVING AVG(loyalty_points) > 2500
ORDER BY avg_loyalty_points DESC;

-- Exercise 5: Top 3 best-selling products by total quantity
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_units_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_units_sold DESC
LIMIT 3;

-- Exercise 6: Revenue by month for Oct-Nov 2024
SELECT
    TO_CHAR(DATE_TRUNC('month', order_date), 'Month YYYY') AS month,
    COUNT(*)                    AS orders,
    SUM(total_amount)           AS revenue,
    ROUND(AVG(total_amount), 0) AS avg_order
FROM orders
WHERE order_date >= '2024-10-01' AND order_date < '2024-12-01'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY DATE_TRUNC('month', order_date);


-- ── CHAPTER 05: JOINS ────────────────────────────────────────

-- Exercise 1: All order items with product names, quantities, subtotals, order date
SELECT
    o.order_id,
    o.order_date::DATE,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal
FROM order_items oi
JOIN orders o  ON oi.order_id  = o.order_id
JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_date DESC, p.product_name;

-- Exercise 2: Employees who processed the most orders
SELECT
    e.first_name || ' ' || e.last_name AS employee_name,
    e.role,
    COUNT(o.order_id) AS orders_processed
FROM employees e
JOIN orders o ON e.employee_id = o.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, e.role
ORDER BY orders_processed DESC;

-- Exercise 3: Customers who have NEVER placed an order
SELECT c.first_name, c.last_name, c.country, c.email
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.last_name;

-- Exercise 4: Top 5 products by total revenue
SELECT
    p.product_name,
    SUM(oi.subtotal)    AS total_revenue,
    SUM(oi.quantity)    AS units_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- Exercise 5: Each store: name, employee count, total revenue
SELECT
    s.store_name,
    COUNT(DISTINCT e.employee_id)   AS employee_count,
    COALESCE(SUM(o.total_amount), 0) AS total_revenue
FROM stores s
LEFT JOIN employees e ON s.store_id = e.store_id
LEFT JOIN orders o    ON s.store_id = o.store_id
GROUP BY s.store_id, s.store_name
ORDER BY total_revenue DESC;

-- Exercise 6: Each order with customer name, store name, item count, total amount
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    s.store_name,
    COUNT(oi.order_item_id) AS items_in_order,
    o.total_amount
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN stores s       ON o.store_id    = s.store_id
JOIN order_items oi ON o.order_id    = oi.order_id
GROUP BY o.order_id, c.first_name, c.last_name, s.store_name, o.total_amount
ORDER BY o.order_id;
