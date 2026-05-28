# Chapter 08 — Data Cleaning with SQL

> *"Dirty data gives clean-looking but wrong answers. 80% of a data analyst's real job is cleaning data before the analysis even begins."*

---

## What You Will Learn
- Finding and handling NULL values
- Removing duplicate records
- Fixing inconsistent text (casing, spaces, formats)
- Standardizing date formats
- Validating data quality
- Detecting outliers
- Building a data cleaning pipeline

---

## Why Data Cleaning Matters

Real-world data is messy. You will find:
- Customer names like `"  amina NALWANGA  "` (extra spaces, wrong case)
- Phone numbers like `"0701234001"`, `"+256701234001"`, `"701234001"` (same number, 3 formats)
- Dates like `"15/11/2024"`, `"Nov 15 2024"`, `"2024-11-15"` (same date, 3 formats)
- Duplicate orders
- Prices stored as text: `"UGX 45,000"` instead of `45000`
- Impossible values: age = -5, quantity = -100

---

## Handling NULL Values

```sql
-- Find all rows with NULL in any important column
SELECT *
FROM customers
WHERE email IS NULL
   OR phone IS NULL
   OR country IS NULL;

-- Count NULLs per column
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(email)   AS missing_email,
    COUNT(*) - COUNT(phone)   AS missing_phone,
    COUNT(*) - COUNT(country) AS missing_country
FROM customers;

-- Replace NULLs with a default value (COALESCE)
SELECT
    first_name,
    COALESCE(email, 'no-email@unknown.com') AS email,
    COALESCE(country, 'Unknown')             AS country,
    COALESCE(loyalty_points, 0)              AS loyalty_points
FROM customers;

-- Update NULLs in the table
UPDATE customers
SET country = 'Uganda'
WHERE country IS NULL
  AND city IN ('Kampala', 'Gulu', 'Mbarara', 'Jinja');

-- NULLIF: convert a value to NULL if it equals something
-- Example: blank strings stored as '' instead of NULL
SELECT NULLIF(email, '') AS clean_email FROM customers;
```

---

## Finding and Removing Duplicates

```sql
-- Step 1: Find duplicates in customers (same email)
SELECT email, COUNT(*) AS occurrences
FROM customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- Step 2: See the full duplicate rows
SELECT *
FROM customers
WHERE email IN (
    SELECT email
    FROM customers
    GROUP BY email
    HAVING COUNT(*) > 1
)
ORDER BY email;

-- Step 3: Keep the most recent record, delete older duplicates
-- (Using ROW_NUMBER to identify the duplicate to keep)
WITH ranked AS (
    SELECT customer_id,
           ROW_NUMBER() OVER (PARTITION BY email ORDER BY created_at DESC) AS rn
    FROM customers
    WHERE email IS NOT NULL
)
DELETE FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM ranked WHERE rn > 1
);

-- Alternative: find duplicates by name
SELECT first_name, last_name, COUNT(*) AS cnt
FROM customers
GROUP BY first_name, last_name
HAVING COUNT(*) > 1;
```

---

## Fixing Text / String Issues

```sql
-- TRIM: remove leading and trailing spaces
UPDATE customers
SET first_name = TRIM(first_name),
    last_name  = TRIM(last_name),
    email      = TRIM(email);

-- UPPER/LOWER: standardize case
UPDATE customers
SET country = UPPER(TRIM(country));
-- 'uganda', ' Uganda ', 'UGANDA' → all become 'UGANDA'

-- Or use proper title case (PostgreSQL)
UPDATE customers
SET first_name = INITCAP(LOWER(TRIM(first_name)));
-- 'AMINA', 'amina', '  amina  ' → 'Amina'

-- REPLACE: fix common data entry errors
UPDATE customers
SET country = REPLACE(country, 'Ugand', 'Uganda')  -- typo
WHERE country = 'Ugand';

-- Standardize phone numbers (remove all non-digits then reformat)
SELECT
    phone,
    REGEXP_REPLACE(phone, '[^0-9]', '', 'g') AS digits_only,
    '+256' || RIGHT(REGEXP_REPLACE(phone, '[^0-9]', '', 'g'), 9) AS standardized
FROM customers
WHERE country = 'Uganda';

-- Fix inconsistent payment method strings
UPDATE orders
SET payment_method = CASE
    WHEN LOWER(TRIM(payment_method)) IN ('mobile money', 'mobilemoney', 'momo', 'mm') THEN 'mobile_money'
    WHEN LOWER(TRIM(payment_method)) IN ('credit card', 'debit card', 'card') THEN 'card'
    WHEN LOWER(TRIM(payment_method)) = 'cash' THEN 'cash'
    ELSE payment_method
END;
```

---

## Fixing Date Issues

```sql
-- Standardize date format (if dates stored as text)
-- 'DD/MM/YYYY' → proper DATE
SELECT
    date_string,
    TO_DATE(date_string, 'DD/MM/YYYY') AS clean_date
FROM orders_with_text_dates;

-- Find dates in the future (likely data entry errors)
SELECT * FROM orders
WHERE order_date > NOW();

-- Find dates far in the past (suspicious)
SELECT * FROM orders
WHERE order_date < '2015-01-01';

-- Find NULL dates
SELECT * FROM orders WHERE order_date IS NULL;
```

---

## Detecting Outliers and Impossible Values

```sql
-- Negative amounts (impossible for sales)
SELECT * FROM orders WHERE total_amount < 0;
SELECT * FROM order_items WHERE quantity <= 0;

-- Prices that are unrealistically high or low
SELECT product_name, unit_price
FROM products
WHERE unit_price > 10000000   -- More than 10 million UGX?
   OR unit_price <= 0;         -- Zero or negative price?

-- Outlier detection using Z-scores (how many standard deviations from mean?)
SELECT
    order_id,
    total_amount,
    (total_amount - AVG(total_amount) OVER ()) /
    NULLIF(STDDEV(total_amount) OVER (), 0) AS z_score
FROM orders
ORDER BY ABS(
    (total_amount - AVG(total_amount) OVER ()) /
    NULLIF(STDDEV(total_amount) OVER (), 0)
) DESC;
-- Values with |z_score| > 3 are statistical outliers

-- Using IQR method for outliers
WITH stats AS (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_amount) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_amount) AS q3
    FROM orders
)
SELECT o.order_id, o.total_amount
FROM orders o, stats
WHERE o.total_amount < stats.q1 - 1.5 * (stats.q3 - stats.q1)
   OR o.total_amount > stats.q3 + 1.5 * (stats.q3 - stats.q1);
```

---

## Data Quality Report Query

```sql
-- A comprehensive data quality check
SELECT
    'customers'                           AS table_name,
    COUNT(*)                              AS total_rows,
    COUNT(*) - COUNT(email)               AS missing_email,
    COUNT(*) - COUNT(phone)               AS missing_phone,
    COUNT(*) - COUNT(country)             AS missing_country,
    COUNT(*) - COUNT(date_of_birth)       AS missing_dob,
    (SELECT COUNT(*) FROM (
        SELECT email FROM customers
        WHERE email IS NOT NULL
        GROUP BY email HAVING COUNT(*) > 1
    ) dups)                               AS duplicate_emails
FROM customers;
```

---

## Building a Cleaning Pipeline

```sql
-- Step 1: Create a staging table with raw data
CREATE TABLE customers_raw AS SELECT * FROM customers_imported;

-- Step 2: Inspect and document issues
-- (run your quality check queries here)

-- Step 3: Create a cleaned view
CREATE VIEW customers_clean AS
SELECT
    customer_id,
    INITCAP(TRIM(first_name))                  AS first_name,
    INITCAP(TRIM(last_name))                   AS last_name,
    LOWER(TRIM(email))                         AS email,
    REGEXP_REPLACE(TRIM(phone), '\s', '')      AS phone,
    INITCAP(TRIM(COALESCE(city, 'Unknown')))   AS city,
    UPPER(TRIM(COALESCE(country, 'UNKNOWN')))  AS country,
    COALESCE(loyalty_points, 0)                AS loyalty_points,
    created_at
FROM customers_raw
WHERE customer_id IS NOT NULL;

-- Step 4: Load to final clean table
INSERT INTO customers_cleaned
SELECT * FROM customers_clean
WHERE email IS NOT NULL  -- Only include rows with email
ON CONFLICT (email) DO NOTHING;  -- Skip duplicates
```

---

## Practice Exercises

Use the retail store dataset with intentional messy data in `datasets/retail_store/customers_messy.csv`:

1. Write a query to produce a data quality report for the customers table.
2. Find all customers whose phone numbers are not in a consistent format.
3. Write an UPDATE statement to trim and title-case all first_name and last_name values.
4. Identify any orders where total_amount doesn't match the sum of order_items subtotals.
5. Find and remove duplicate customers (same email), keeping the most recently created record.
6. Build a cleaned view of the products table that handles NULLs in cost_price.

*Solutions: [solutions/chapter-08-solutions.sql](../solutions/chapter-08-solutions.sql)*

---

## 👉 Next: [Chapter 09 — SQL for Analytics](../09-sql-for-analytics/README.md)
