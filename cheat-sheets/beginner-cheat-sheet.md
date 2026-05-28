# SQL Cheat Sheet — Beginner Edition

**Author: Paul Sentongo | SQL Made Simple**

---

## Creating & Managing Tables

```sql
-- Create a table
CREATE TABLE table_name (
    id          SERIAL PRIMARY KEY,
    column_name DATA_TYPE CONSTRAINT
);

-- Delete a table (careful — this deletes everything!)
DROP TABLE table_name;

-- Add a column to existing table
ALTER TABLE table_name ADD COLUMN column_name DATA_TYPE;

-- Remove a column
ALTER TABLE table_name DROP COLUMN column_name;

-- Rename a column
ALTER TABLE table_name RENAME COLUMN old_name TO new_name;
```

---

## Data Types Quick Reference

| Type | Use For | Example |
|---|---|---|
| `SERIAL` | Auto-incrementing IDs | 1, 2, 3... |
| `INTEGER` | Whole numbers | 42, -7, 10000 |
| `DECIMAL(p,s)` | Money, prices | 9999.99 |
| `VARCHAR(n)` | Short text | 'Kampala' |
| `TEXT` | Long text | Full descriptions |
| `BOOLEAN` | True/False | TRUE, FALSE |
| `DATE` | Calendar date | '2024-11-15' |
| `TIMESTAMP` | Date + time | '2024-11-15 14:30:00' |

---

## Inserting Data

```sql
-- Insert one row
INSERT INTO customers (first_name, last_name, country)
VALUES ('Amina', 'Nalwanga', 'Uganda');

-- Insert multiple rows
INSERT INTO customers (first_name, last_name, country)
VALUES
    ('John',  'Okello', 'Kenya'),
    ('Grace', 'Mensah', 'Ghana');
```

---

## Selecting Data

```sql
-- All columns, all rows
SELECT * FROM customers;

-- Specific columns
SELECT first_name, last_name FROM customers;

-- With an alias
SELECT first_name AS name FROM customers;

-- Combine columns
SELECT first_name || ' ' || last_name AS full_name FROM customers;

-- Remove duplicates
SELECT DISTINCT country FROM customers;

-- Limit results
SELECT * FROM customers LIMIT 10;

-- Skip rows (pagination)
SELECT * FROM customers LIMIT 10 OFFSET 20;
```

---

## Filtering with WHERE

```sql
-- Equal
WHERE country = 'Uganda'

-- Not equal
WHERE country != 'Uganda'
WHERE country <> 'Uganda'

-- Greater / Less than
WHERE price > 10000
WHERE price >= 10000
WHERE price < 10000
WHERE price <= 10000

-- Range
WHERE price BETWEEN 5000 AND 20000

-- List of values
WHERE country IN ('Uganda', 'Kenya', 'Ghana')

-- Pattern matching
WHERE name LIKE 'A%'        -- starts with A
WHERE name LIKE '%Okello'   -- ends with Okello
WHERE name LIKE '%mina%'    -- contains mina

-- NULL checks
WHERE email IS NULL
WHERE email IS NOT NULL

-- Multiple conditions
WHERE country = 'Uganda' AND loyalty_points > 1000
WHERE country = 'Uganda' OR country = 'Kenya'
WHERE NOT country = 'Uganda'
```

---

## Sorting

```sql
-- Sort A to Z (ascending is default)
ORDER BY last_name ASC

-- Sort Z to A (descending)
ORDER BY last_name DESC

-- Sort by multiple columns
ORDER BY country ASC, last_name ASC
```

---

## Updating Data

```sql
-- Update specific rows
UPDATE customers
SET loyalty_points = 1000
WHERE customer_id = 5;

-- Update multiple columns
UPDATE customers
SET city = 'Kampala',
    country = 'Uganda'
WHERE customer_id = 5;

-- ⚠️ DANGER: This updates EVERY row!
-- UPDATE customers SET loyalty_points = 0;
-- Always use WHERE when updating!
```

---

## Deleting Data

```sql
-- Delete specific rows
DELETE FROM customers
WHERE customer_id = 5;

-- ⚠️ DANGER: This deletes EVERY row!
-- DELETE FROM customers;
-- Always use WHERE when deleting!

-- Delete all rows but keep the table structure
TRUNCATE TABLE customers;
```

---

## Aggregation Functions

```sql
COUNT(*)           -- Count all rows
COUNT(column)      -- Count non-null values
SUM(column)        -- Add up all values
AVG(column)        -- Calculate average
MIN(column)        -- Find smallest value
MAX(column)        -- Find largest value
ROUND(number, 2)   -- Round to 2 decimal places
```

---

## GROUP BY and HAVING

```sql
-- Group and count
SELECT country, COUNT(*) AS total
FROM customers
GROUP BY country
ORDER BY total DESC;

-- Filter groups (HAVING works like WHERE but for groups)
SELECT country, COUNT(*) AS total
FROM customers
GROUP BY country
HAVING COUNT(*) > 2;  -- only countries with more than 2 customers
```

---

## JOIN Types

```sql
-- INNER JOIN: Only matching rows
SELECT c.name, o.amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- LEFT JOIN: All from left + matches from right
SELECT c.name, o.amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- RIGHT JOIN: All from right + matches from left
SELECT c.name, o.amount
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- FULL OUTER JOIN: Everything from both
SELECT c.name, o.amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;
```

---

## Query Execution Order

SQL processes clauses in this order (even though you write SELECT first):

```
1. FROM          -- Which table(s)?
2. JOIN          -- Connect other tables
3. WHERE         -- Filter rows
4. GROUP BY      -- Group into buckets
5. HAVING        -- Filter the groups
6. SELECT        -- Choose what to show
7. DISTINCT      -- Remove duplicates
8. ORDER BY      -- Sort
9. LIMIT/OFFSET  -- Limit results
```

---

## Common String Functions

```sql
UPPER(text)              -- 'hello' → 'HELLO'
LOWER(text)              -- 'HELLO' → 'hello'
LENGTH(text)             -- 'hello' → 5
TRIM(text)               -- '  hello  ' → 'hello'
SUBSTRING(text, 1, 3)    -- 'hello' → 'hel'
REPLACE(text, 'a', 'b')  -- 'cat' → 'cbt'
CONCAT(a, b)             -- 'hello' + ' world' → 'hello world'
```

---

## Common Date Functions (PostgreSQL)

```sql
NOW()                           -- current date and time
CURRENT_DATE                    -- today's date
CURRENT_TIME                    -- current time
EXTRACT(YEAR FROM date_col)     -- get the year
EXTRACT(MONTH FROM date_col)    -- get the month
DATE_TRUNC('month', timestamp)  -- truncate to start of month
AGE(date_col)                   -- age from a date to now
date_col + INTERVAL '7 days'    -- add 7 days to a date
```

---

## Useful Tips

```sql
-- Add a comment in SQL
-- This is a single-line comment

/* This is a
   multi-line comment */

-- Check the structure of a table (PostgreSQL)
\d table_name

-- List all tables (PostgreSQL)
\dt

-- Format numbers
TO_CHAR(number, 'FM999,999,999')  -- adds commas: 1,234,567

-- Handle NULLs
COALESCE(column, 'default_value')  -- use 'default_value' if NULL
NULLIF(column, 0)                   -- return NULL if column = 0
```

---

## Performance Quick Tips

```sql
-- ✅ Do: Select only what you need
SELECT name, email FROM customers;

-- ❌ Avoid: Selecting everything when you don't need it
SELECT * FROM customers;

-- ✅ Do: Filter early
SELECT * FROM orders WHERE order_date >= '2024-01-01';

-- ✅ Do: Use LIMIT when testing
SELECT * FROM large_table LIMIT 100;

-- ✅ Do: Use indexes on columns you filter by often
CREATE INDEX idx_customers_country ON customers(country);
```

---

*Full cheat sheets for Intermediate and Advanced SQL are in [cheat-sheets/](../).*  
*By Paul Sentongo — SQL Made Simple*
