# Chapter 26 — SQL Variants Comparison

> *"SQL is a standard, but every database engine speaks its own dialect. The core is the same everywhere. The edges are different."*

---

## What You Will Learn
- The SQL standard vs dialects
- Key differences between PostgreSQL, MySQL, SQLite, BigQuery, and Snowflake
- Syntax that differs across databases
- How to write portable SQL
- Which database to choose and when

---

## The SQL Standard

ANSI SQL is the standard. Every major database implements it, but adds its own extensions. The core — SELECT, WHERE, JOIN, GROUP BY, ORDER BY — is almost identical everywhere. The differences show up in:
- Data types
- String functions
- Date functions
- Window function syntax details
- Auto-increment syntax
- NULL handling edge cases
- Full-text search

---

## PostgreSQL

The most standards-compliant open-source database. The default choice for serious applications.

```sql
-- Auto-increment primary key
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,     -- or BIGSERIAL for large tables
    ...
);

-- String concatenation
SELECT first_name || ' ' || last_name AS full_name FROM customers;

-- Date math
SELECT order_date + INTERVAL '30 days' AS due_date FROM orders;
SELECT AGE(order_date) AS time_since_order FROM orders;
SELECT DATE_TRUNC('month', order_date) AS month FROM orders;

-- String functions
SELECT UPPER(first_name), LOWER(email), TRIM(city) FROM customers;
SELECT LENGTH(product_name) FROM products;
SELECT SUBSTRING(email FROM 1 FOR POSITION('@' IN email) - 1) AS email_user FROM customers;

-- Case-insensitive search
SELECT * FROM products WHERE product_name ILIKE '%flour%';

-- Array and JSON (PostgreSQL specific)
SELECT tags FROM articles WHERE 'SQL' = ANY(tags);
SELECT data->>'name' FROM settings WHERE data->>'active' = 'true';

-- Window functions
SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn FROM orders;
```

---

## MySQL / MariaDB

The most widely deployed database (web apps, WordPress, e-commerce platforms).

```sql
-- Auto-increment primary key
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,   -- not SERIAL
    ...
);

-- String concatenation (uses CONCAT function, not ||)
SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM customers;
-- Note: || is NOT string concat in MySQL — it's OR operator!

-- Date math
SELECT order_date + INTERVAL 30 DAY AS due_date FROM orders;   -- no quotes around 30
SELECT DATEDIFF(CURRENT_DATE, order_date) AS days_since_order FROM orders;
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month FROM orders;

-- String functions
SELECT UPPER(first_name), LOWER(email), TRIM(city) FROM customers;
SELECT CHAR_LENGTH(product_name) FROM products;
SELECT SUBSTRING(email, 1, LOCATE('@', email) - 1) AS email_user FROM customers;

-- Case-insensitive search (MySQL is case-insensitive by default for = and LIKE)
SELECT * FROM products WHERE product_name LIKE '%flour%';
-- No ILIKE needed

-- No OVER() for window functions in MySQL 5.x — added in MySQL 8.0
SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn FROM orders;
-- Only works in MySQL 8.0+
```

---

## SQLite

A file-based database. No server needed. Perfect for mobile apps, desktop apps, and learning.

```sql
-- Auto-increment primary key
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,   -- different syntax
    ...
);
-- Or just: order_id INTEGER PRIMARY KEY  (SQLite auto-increments without AUTOINCREMENT)

-- String concatenation (same as PostgreSQL)
SELECT first_name || ' ' || last_name AS full_name FROM customers;

-- Date math (SQLite stores dates as text or numbers)
SELECT date(order_date, '+30 days') AS due_date FROM orders;
SELECT julianday('now') - julianday(order_date) AS days_since_order FROM orders;
SELECT strftime('%Y-%m', order_date) AS month FROM orders;

-- Limited type system (SQLite uses dynamic typing)
-- TEXT, INTEGER, REAL, BLOB, NULL
-- All others are converted: VARCHAR → TEXT, DECIMAL → REAL, etc.

-- No BOOLEAN type (use 0 and 1)
SELECT * FROM products WHERE is_active = 1;

-- Limited ALTER TABLE (cannot add NOT NULL constraint, drop columns, etc.)
-- You must recreate the table instead

-- Window functions (SQLite 3.25+ supports them)
SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn FROM orders;
```

---

## BigQuery (Google)

A cloud data warehouse optimized for analytical queries on very large datasets.

```sql
-- No auto-increment (cloud warehouses don't typically use serial IDs)
-- Use UUIDs or load IDs from source systems

-- String concatenation
SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM customers;
-- Or: first_name || ' ' || last_name

-- Date functions (BigQuery specific)
SELECT DATE_ADD(order_date, INTERVAL 30 DAY) AS due_date FROM orders;
SELECT DATE_DIFF(CURRENT_DATE(), order_date, DAY) AS days_since_order FROM orders;
SELECT DATE_TRUNC(order_date, MONTH) AS month FROM orders;
SELECT FORMAT_DATE('%Y-%m', order_date) AS month_str FROM orders;

-- Backtick table names (project.dataset.table format)
SELECT * FROM `my-project.retail.orders` WHERE order_date >= '2024-01-01';

-- Nested/repeated fields (BigQuery supports ARRAY and STRUCT)
SELECT order_id, item.product_id, item.quantity
FROM orders, UNNEST(items) AS item;

-- LIMIT is different: you still use LIMIT, but it reads all data first (costs money)
-- Use WHERE clauses on partition columns to reduce data scanned

-- Approximate aggregation (faster, slightly inaccurate)
SELECT APPROX_COUNT_DISTINCT(customer_id) FROM orders;
```

---

## Snowflake

A cloud data warehouse used widely in enterprise analytics.

```sql
-- Auto-increment
CREATE TABLE orders (
    order_id INTEGER AUTOINCREMENT PRIMARY KEY,
    ...
);

-- String concatenation
SELECT first_name || ' ' || last_name AS full_name FROM customers;
-- Or: CONCAT(first_name, ' ', last_name)

-- Date functions
SELECT DATEADD(day, 30, order_date) AS due_date FROM orders;
SELECT DATEDIFF(day, order_date, CURRENT_DATE()) AS days_since_order FROM orders;
SELECT DATE_TRUNC('month', order_date) AS month FROM orders;
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month_str FROM orders;

-- Snowflake variant (JSON-like type)
SELECT data:name::STRING, data:price::FLOAT FROM products;

-- Zero-copy cloning (Snowflake specific — create a copy without duplicating data)
CREATE TABLE orders_backup CLONE orders;

-- Time travel (query data as it was in the past)
SELECT * FROM orders AT (OFFSET => -3600);  -- 1 hour ago
SELECT * FROM orders BEFORE (TIMESTAMP => '2024-11-01 12:00:00');
```

---

## Quick Comparison Table

| Feature | PostgreSQL | MySQL 8 | SQLite | BigQuery | Snowflake |
|---|---|---|---|---|---|
| Auto-increment | SERIAL | AUTO_INCREMENT | AUTOINCREMENT | — | AUTOINCREMENT |
| String concat | `||` | CONCAT() | `||` | CONCAT() or `||` | `||` |
| Case-insensitive search | ILIKE | LIKE | LIKE (always) | LOWER() comparison | ILIKE |
| Date truncation | DATE_TRUNC | DATE_FORMAT | strftime | DATE_TRUNC | DATE_TRUNC |
| Window functions | Full support | MySQL 8+ | SQLite 3.25+ | Full support | Full support |
| JSON support | Full (jsonb) | JSON type | Limited | JSON/STRUCT | VARIANT |
| Free | Yes | Yes | Yes | Usage billing | Usage billing |
| Best for | General purpose | Web apps | Mobile/embedded | Cloud analytics | Enterprise analytics |

---

## Writing Portable SQL

If you need your SQL to work across databases, stick to ANSI SQL:

```sql
-- Portable (works everywhere)
SELECT first_name, last_name FROM customers WHERE country = 'Uganda';
SELECT COUNT(*), SUM(total_amount) FROM orders;
SELECT o.order_id, c.first_name FROM orders o JOIN customers c ON o.customer_id = c.customer_id;

-- Not portable (use database-specific versions)
-- PostgreSQL: ILIKE, ||, DATE_TRUNC, SERIAL
-- MySQL: CONCAT, AUTO_INCREMENT, DATE_FORMAT
-- BigQuery: backtick table names, UNNEST, APPROX_*
```

---

## Which Database Should You Use?

| You want | Use |
|---|---|
| Learning SQL for the first time | SQLite (no setup needed) |
| Building a web application | PostgreSQL or MySQL |
| Analytics at any scale, local | PostgreSQL (with DuckDB for files) |
| Analytics at cloud scale | BigQuery, Snowflake, or Redshift |
| Mobile or desktop app | SQLite |
| Maximum SQL standards compliance | PostgreSQL |

---

## Next: [Chapter 27 — Database Engines Comparison](../27-database-engines-comparison/README.md)
