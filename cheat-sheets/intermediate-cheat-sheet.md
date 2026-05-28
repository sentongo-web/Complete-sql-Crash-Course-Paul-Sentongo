# SQL Cheat Sheet — Intermediate Edition

**Author: Paul Sentongo | SQL Made Simple**

---

## JOINs Quick Reference

```sql
-- INNER JOIN: only matching rows
FROM a JOIN b ON a.id = b.a_id

-- LEFT JOIN: all rows from a, nulls where no match in b
FROM a LEFT JOIN b ON a.id = b.a_id

-- RIGHT JOIN: all rows from b
FROM a RIGHT JOIN b ON a.id = b.a_id

-- FULL OUTER JOIN: everything from both
FROM a FULL OUTER JOIN b ON a.id = b.a_id

-- CROSS JOIN: every combination
FROM a CROSS JOIN b

-- SELF JOIN: table joins itself
FROM employees e JOIN employees m ON e.manager_id = m.employee_id

-- Multi-table join
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p  ON o.product_id  = p.product_id
```

---

## Aggregation Functions

```sql
COUNT(*)              -- all rows
COUNT(col)            -- non-null values only
COUNT(DISTINCT col)   -- unique non-null values
SUM(col)              -- total
AVG(col)              -- average
MIN(col)              -- smallest
MAX(col)              -- largest
ROUND(value, 2)       -- round to decimal places

-- Conditional count
SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END)
COUNT(*) FILTER (WHERE status = 'completed')  -- PostgreSQL

-- Aggregate with filter
AVG(salary) FILTER (WHERE department = 'Engineering')
```

---

## GROUP BY and HAVING

```sql
-- Basic
SELECT col, COUNT(*) FROM t GROUP BY col;

-- Multiple columns
SELECT dept, city, AVG(salary) FROM employees GROUP BY dept, city;

-- Filter groups (HAVING = WHERE for groups)
SELECT country, COUNT(*) AS cnt
FROM customers
GROUP BY country
HAVING COUNT(*) > 3;

-- WHERE + HAVING (WHERE filters rows, HAVING filters groups)
SELECT dept, AVG(salary) AS avg_sal
FROM employees
WHERE is_active = TRUE          -- filter rows first
GROUP BY dept
HAVING AVG(salary) > 3000000;  -- then filter groups
```

---

## Subqueries

```sql
-- In WHERE
WHERE customer_id IN (SELECT customer_id FROM orders)
WHERE salary > (SELECT AVG(salary) FROM employees)

-- In FROM (derived table — alias required)
SELECT * FROM (
    SELECT dept, AVG(salary) AS avg FROM employees GROUP BY dept
) AS dept_avg
WHERE avg > 3000000;

-- In SELECT (scalar subquery)
SELECT name,
       (SELECT COUNT(*) FROM orders WHERE customer_id = c.customer_id) AS orders
FROM customers c;

-- EXISTS / NOT EXISTS
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id)
WHERE NOT EXISTS (...)
```

---

## Common Table Expressions (CTEs)

```sql
-- Single CTE
WITH summary AS (
    SELECT customer_id, SUM(amount) AS total
    FROM orders GROUP BY customer_id
)
SELECT c.name, s.total
FROM customers c JOIN summary s ON c.customer_id = s.customer_id;

-- Multiple CTEs
WITH
revenue AS (SELECT store_id, SUM(amount) AS rev FROM orders GROUP BY store_id),
ranked AS (SELECT *, RANK() OVER (ORDER BY rev DESC) AS rk FROM revenue)
SELECT * FROM ranked WHERE rk <= 3;

-- Recursive CTE
WITH RECURSIVE org AS (
    SELECT id, name, manager_id, 1 AS level
    FROM employees WHERE manager_id IS NULL
    UNION ALL
    SELECT e.id, e.name, e.manager_id, o.level + 1
    FROM employees e JOIN org o ON e.manager_id = o.id
)
SELECT * FROM org ORDER BY level, name;
```

---

## Window Functions

```sql
-- Syntax
function() OVER (
    PARTITION BY col   -- group within the window
    ORDER BY col       -- ordering for ranking/running calcs
    ROWS BETWEEN ...   -- frame definition
)

-- Ranking
ROW_NUMBER() OVER (ORDER BY salary DESC)       -- 1,2,3,4,5...
RANK()       OVER (ORDER BY salary DESC)       -- 1,2,2,4... (skips)
DENSE_RANK() OVER (ORDER BY salary DESC)       -- 1,2,2,3... (no skips)

-- Ranking within groups
RANK() OVER (PARTITION BY dept ORDER BY salary DESC)

-- Running total
SUM(amount) OVER (ORDER BY date)

-- Running total per group
SUM(amount) OVER (PARTITION BY store_id ORDER BY date)

-- Compare to previous/next row
LAG(amount) OVER (ORDER BY date)               -- previous row
LEAD(amount) OVER (ORDER BY date)              -- next row
LAG(amount, 2) OVER (ORDER BY date)            -- 2 rows back

-- Moving average (3-row window)
AVG(amount) OVER (ORDER BY date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)

-- % of total
amount / SUM(amount) OVER () * 100

-- Divide into buckets
NTILE(4) OVER (ORDER BY salary DESC)           -- quartile (1-4)
PERCENT_RANK() OVER (ORDER BY salary)          -- 0.0 to 1.0
```

---

## CASE Statements

```sql
-- Simple CASE
CASE status
    WHEN 'completed' THEN 'Done'
    WHEN 'pending'   THEN 'In Progress'
    ELSE 'Unknown'
END

-- Searched CASE (conditions, not values)
CASE
    WHEN salary > 5000000 THEN 'Senior'
    WHEN salary > 3000000 THEN 'Mid'
    ELSE 'Junior'
END AS level

-- CASE in WHERE
WHERE CASE WHEN type = 'vip' THEN loyalty_points > 5000 ELSE TRUE END

-- CASE in ORDER BY
ORDER BY CASE status WHEN 'urgent' THEN 1 WHEN 'normal' THEN 2 ELSE 3 END
```

---

## String Functions

```sql
UPPER(text)                        -- 'hello' → 'HELLO'
LOWER(text)                        -- 'HELLO' → 'hello'
INITCAP(text)                      -- 'hello world' → 'Hello World'
TRIM(text)                         -- remove leading/trailing spaces
LTRIM(text) / RTRIM(text)          -- trim one side only
LENGTH(text)                       -- character count
SUBSTRING(text, start, length)     -- extract part of string
LEFT(text, n) / RIGHT(text, n)     -- first/last n characters
REPLACE(text, old, new)            -- replace all occurrences
SPLIT_PART(text, delimiter, n)     -- split by delimiter, get nth part
POSITION('x' IN text)             -- find position of substring
CONCAT(a, b, c)                    -- concatenate strings
a || b                             -- also concatenates (PostgreSQL)
LPAD(text, len, char)              -- pad left to length
REGEXP_REPLACE(text, pattern, replacement, flags)
LIKE '%pattern%'                   -- case-sensitive pattern match
ILIKE '%pattern%'                  -- case-insensitive (PostgreSQL)
```

---

## Date & Time Functions (PostgreSQL)

```sql
NOW()                              -- current timestamp
CURRENT_DATE                       -- today
CURRENT_TIME                       -- current time
DATE_TRUNC('month', ts)            -- truncate to start of month
EXTRACT(YEAR FROM date)            -- extract year
EXTRACT(MONTH FROM date)           -- extract month
EXTRACT(DOW FROM date)             -- day of week (0=Sunday)
date + INTERVAL '7 days'           -- add time
AGE(date1, date2)                  -- interval between dates
date1 - date2                      -- number of days between
TO_CHAR(date, 'DD Month YYYY')     -- format as string
TO_DATE('15/11/2024', 'DD/MM/YYYY')-- parse from string
date_trunc('week', NOW())          -- start of current week
```

---

## NULL Handling

```sql
COALESCE(a, b, c)          -- return first non-null value
NULLIF(a, b)                -- return NULL if a = b, else a
IS NULL / IS NOT NULL       -- test for null
CASE WHEN x IS NULL THEN 0 ELSE x END  -- same as COALESCE(x, 0)

-- NULLs in aggregates: all aggregate functions ignore NULLs
AVG(salary)  -- ignores NULL salaries
COUNT(email) -- only counts non-NULL emails
COUNT(*)     -- counts all rows including NULLs
```

---

## Data Cleaning Patterns

```sql
-- Remove duplicates (keep latest by id)
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY email ORDER BY id DESC) AS rn
    FROM customers
)
DELETE FROM customers WHERE customer_id IN (SELECT customer_id FROM ranked WHERE rn > 1);

-- Fix case
UPDATE t SET name = INITCAP(LOWER(TRIM(name)));

-- Standardize enum values
UPDATE t SET status = LOWER(TRIM(status));

-- Replace bad values
UPDATE t SET country = 'Uganda' WHERE country IN ('Ugand', 'ugand', 'UGANDA ');

-- Find outliers (z-score > 3)
WHERE ABS((value - AVG(value) OVER ()) / NULLIF(STDDEV(value) OVER (), 0)) > 3
```

---

## Performance Quick Tips (Intermediate)

```sql
-- Use EXPLAIN ANALYZE to see the query plan
EXPLAIN ANALYZE SELECT ...;

-- Filter early — WHERE before JOIN where possible
-- Add indexes on join columns and frequently filtered columns
CREATE INDEX idx_orders_customer_id ON orders(customer_id);

-- Avoid functions on indexed columns in WHERE
-- ❌ Slow: WHERE EXTRACT(YEAR FROM date) = 2024
-- ✅ Fast: WHERE date >= '2024-01-01' AND date < '2025-01-01'

-- Use EXISTS instead of IN for large subqueries
-- EXISTS stops at first match; IN checks all values

-- Avoid SELECT * in production — list only needed columns
```

---

*Part of SQL Made Simple by Paul Sentongo*
*Next: [Advanced Cheat Sheet](advanced-cheat-sheet.md)*
