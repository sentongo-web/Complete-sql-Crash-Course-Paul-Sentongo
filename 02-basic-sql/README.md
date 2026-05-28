# Chapter 02 — Basic SQL

> *"SELECT is the most important word in SQL. Once you understand it fully, everything else starts to make sense."*

---

## What You Will Learn

- The complete `SELECT` statement
- How to insert, update, and delete data
- String operations and aliases
- Filtering with `WHERE` and all its operators
- Working with `NULL` values
- The `DISTINCT` keyword
- Pattern matching with `LIKE`

---

## Baby-Simple Explanation

SQL has four main operations for data. Think of them like things you do with a spreadsheet:

| SQL Command | What It Does | Spreadsheet Equivalent |
|---|---|---|
| `SELECT` | Read/view data | Look at rows |
| `INSERT` | Add new data | Add a new row |
| `UPDATE` | Change existing data | Edit a cell |
| `DELETE` | Remove data | Delete a row |

These four are called **CRUD** — Create, Read, Update, Delete. Every system you build will use these four operations.

---

## The SELECT Statement (In Depth)

### Anatomy of a SELECT Statement

```sql
SELECT   first_name, last_name    -- Which columns to show
FROM     customers                -- Which table to look in
WHERE    country = 'Uganda'       -- Which rows to include
ORDER BY last_name ASC            -- How to sort them
LIMIT    10;                      -- How many to return
```

You don't need all of these — the minimum is just:
```sql
SELECT * FROM customers;
```

### Selecting Columns

```sql
-- All columns (use for exploration, not production)
SELECT * FROM customers;

-- Specific columns (preferred — faster and clearer)
SELECT first_name, last_name, country FROM customers;

-- With aliases (rename columns in output)
SELECT
    first_name   AS "First Name",
    last_name    AS "Last Name",
    loyalty_points AS points
FROM customers;

-- Calculated columns
SELECT
    first_name || ' ' || last_name AS full_name,
    unit_price * 1.18              AS price_with_vat
FROM products;
```

---

## INSERT — Adding Data

```sql
-- Insert one row (specify columns explicitly)
INSERT INTO customers (first_name, last_name, email, country)
VALUES ('Amina', 'Nalwanga', 'amina@email.com', 'Uganda');

-- Insert multiple rows at once (more efficient)
INSERT INTO products (product_name, unit_price, category_id)
VALUES
    ('Maize Flour 2kg',  8500,  1),
    ('Cooking Oil 2L',  18000,  4),
    ('Sugar 2kg',        9500,  4);

-- Insert from another query
INSERT INTO vip_customers (customer_id, name)
SELECT customer_id, first_name || ' ' || last_name
FROM customers
WHERE loyalty_points > 5000;
```

---

## UPDATE — Changing Data

```sql
-- Update one column for one row
UPDATE customers
SET loyalty_points = 5000
WHERE customer_id = 1;

-- Update multiple columns
UPDATE customers
SET
    city = 'Kampala',
    country = 'Uganda',
    loyalty_points = loyalty_points + 100  -- add 100 to existing points
WHERE customer_id = 1;

-- Update based on a calculation
UPDATE products
SET unit_price = unit_price * 1.10   -- increase all prices by 10%
WHERE category_id = 2;               -- only for beverages

-- ⚠️ The most dangerous query in SQL:
-- UPDATE customers SET loyalty_points = 0;
-- No WHERE = affects EVERY ROW. Always double-check!
```

---

## DELETE — Removing Data

```sql
-- Delete one specific row
DELETE FROM customers
WHERE customer_id = 100;

-- Delete based on a condition
DELETE FROM orders
WHERE status = 'cancelled'
  AND order_date < '2024-01-01';

-- ⚠️ Delete ALL rows (keeps table structure)
-- DELETE FROM customers;  -- USE CAREFULLY!

-- Remove ALL rows AND the table itself
-- DROP TABLE customers;   -- EXTREMELY IRREVERSIBLE!
```

---

## WHERE Clause — All Operators

### Comparison Operators

```sql
WHERE price = 8500           -- exactly equal
WHERE price != 8500          -- not equal
WHERE price <> 8500          -- also not equal
WHERE price > 8500           -- greater than
WHERE price >= 8500          -- greater than or equal
WHERE price < 8500           -- less than
WHERE price <= 8500          -- less than or equal
```

### Range: BETWEEN

```sql
-- Prices between 5,000 and 20,000 (inclusive)
WHERE unit_price BETWEEN 5000 AND 20000

-- Orders placed in November 2024
WHERE order_date BETWEEN '2024-11-01' AND '2024-11-30'
```

### List: IN

```sql
-- Customers from East Africa
WHERE country IN ('Uganda', 'Kenya', 'Tanzania', 'Rwanda', 'Burundi')

-- Orders with specific statuses
WHERE status IN ('completed', 'pending')

-- Products not in these categories
WHERE category_id NOT IN (1, 2, 3)
```

### Pattern: LIKE

The `%` means "any characters". The `_` means "exactly one character".

```sql
WHERE name LIKE 'A%'          -- starts with A (Amina, Agnes, Aisha...)
WHERE name LIKE '%Okello'     -- ends with Okello
WHERE name LIKE '%mina%'      -- contains 'mina' anywhere
WHERE code LIKE 'UG___'       -- UG followed by exactly 3 characters
WHERE name ILIKE '%amina%'    -- case-insensitive (PostgreSQL)
```

### NULL Values

`NULL` means "no value" or "unknown". It is not zero, not empty string — it is the absence of a value.

```sql
WHERE email IS NULL            -- has no email
WHERE email IS NOT NULL        -- has an email
WHERE COALESCE(email, '') = '' -- email is NULL or empty string
```

**Important:** `WHERE email = NULL` does NOT work! You must use `IS NULL`.

### Combining Conditions: AND, OR, NOT

```sql
-- Both conditions must be true
WHERE country = 'Uganda' AND loyalty_points > 2000

-- At least one condition must be true
WHERE country = 'Uganda' OR country = 'Kenya'

-- Negate a condition
WHERE NOT country = 'Uganda'
WHERE country != 'Uganda'    -- same result

-- Complex conditions (use parentheses for clarity)
WHERE (country = 'Uganda' OR country = 'Kenya')
  AND loyalty_points > 1000
```

---

## DISTINCT — Remove Duplicates

```sql
-- Without DISTINCT: shows each country once per customer (many duplicates)
SELECT country FROM customers;
-- Uganda, Kenya, Ghana, Ghana, Uganda...

-- With DISTINCT: each value appears only once
SELECT DISTINCT country FROM customers;
-- Uganda, Kenya, Ghana, Senegal...

-- Count of unique countries
SELECT COUNT(DISTINCT country) AS unique_countries FROM customers;
```

---

## ORDER BY — Sorting

```sql
-- Single column, A-Z
SELECT * FROM customers ORDER BY last_name ASC;

-- Single column, Z-A
SELECT * FROM customers ORDER BY last_name DESC;

-- Multiple columns
SELECT * FROM customers
ORDER BY country ASC, last_name ASC;  -- sort by country, then by name within each country

-- Sort by a calculated value
SELECT product_name, unit_price, cost_price,
       (unit_price - cost_price) AS profit
FROM products
ORDER BY profit DESC;

-- Sort using column position (1 = first SELECT column)
SELECT country, COUNT(*) AS total
FROM customers
GROUP BY country
ORDER BY 2 DESC;  -- sorts by total (2nd column)
```

---

## LIMIT and OFFSET — Pagination

```sql
-- First 10 rows
SELECT * FROM products LIMIT 10;

-- Rows 11-20 (skip the first 10)
SELECT * FROM products LIMIT 10 OFFSET 10;

-- Rows 21-30
SELECT * FROM products LIMIT 10 OFFSET 20;

-- Top 5 most expensive products
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 5;
```

---

## Common Mistakes

### Mistake 1: UPDATE/DELETE Without WHERE

```sql
-- ❌ DELETES ALL ROWS!
DELETE FROM orders;

-- ✅ Only deletes cancelled orders
DELETE FROM orders WHERE status = 'cancelled';
```

### Mistake 2: Using = for NULL

```sql
-- ❌ This returns nothing! NULL != NULL in SQL logic
WHERE email = NULL

-- ✅ Correct
WHERE email IS NULL
```

### Mistake 3: SELECT * in Production

```sql
-- ❌ Bad for performance — reads all columns even if you need 2
SELECT * FROM orders;

-- ✅ Better — reads only what you need
SELECT order_id, customer_id, total_amount FROM orders;
```

### Mistake 4: Confusing AND with OR

```sql
-- ❌ This means: Uganda AND Kenya — a customer can't be from both!
-- (Returns 0 rows)
WHERE country = 'Uganda' AND country = 'Kenya'

-- ✅ Use OR when you want rows matching either condition
WHERE country = 'Uganda' OR country = 'Kenya'

-- ✅ Or more cleanly, use IN
WHERE country IN ('Uganda', 'Kenya')
```

---

## Practice Queries Using the Retail Dataset

```sql
-- 1. Show all products with their category and profit margin
SELECT
    p.product_name,
    cat.category_name,
    p.unit_price,
    p.cost_price,
    ROUND((p.unit_price - p.cost_price), 2) AS profit_per_unit
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
ORDER BY profit_per_unit DESC;

-- 2. Find all orders paid with mobile money in November 2024
SELECT
    order_id,
    order_date,
    total_amount,
    payment_method
FROM orders
WHERE payment_method = 'mobile_money'
  AND order_date >= '2024-11-01'
  AND order_date < '2024-12-01'
ORDER BY total_amount DESC;

-- 3. Find customers with unusual names (pattern matching)
SELECT first_name, last_name
FROM customers
WHERE first_name LIKE 'A%'     -- starts with A
   OR first_name LIKE 'E%'     -- or starts with E
ORDER BY first_name;

-- 4. Products that need restocking (low stock)
SELECT product_name, stock_quantity, unit, supplier
FROM products
WHERE stock_quantity < 150
  AND is_available = TRUE
ORDER BY stock_quantity ASC;

-- 5. High-value customers from Uganda
SELECT
    first_name || ' ' || last_name AS customer_name,
    city,
    loyalty_points
FROM customers
WHERE country = 'Uganda'
  AND loyalty_points BETWEEN 2000 AND 10000
ORDER BY loyalty_points DESC;
```

---

## Summary

| Command | Action | Example |
|---|---|---|
| `SELECT col FROM table` | Read data | `SELECT name FROM customers` |
| `INSERT INTO table VALUES` | Add data | `INSERT INTO customers VALUES (...)` |
| `UPDATE table SET col = val WHERE` | Change data | `UPDATE customers SET points = 100 WHERE id = 1` |
| `DELETE FROM table WHERE` | Remove data | `DELETE FROM orders WHERE status = 'cancelled'` |
| `WHERE condition` | Filter rows | `WHERE country = 'Uganda'` |
| `ORDER BY col` | Sort results | `ORDER BY name ASC` |
| `LIMIT n` | Restrict row count | `LIMIT 10` |
| `DISTINCT` | Unique values only | `SELECT DISTINCT country` |

---

## 👉 Next Chapter: [Chapter 03 — Filtering & Sorting (Deep Dive)](../03-filtering-sorting/README.md)

In Chapter 03, we go deeper into filtering, explore advanced WHERE patterns, and work through real business questions with the retail dataset.
