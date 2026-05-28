# Chapter 10 — SQL for Data Engineering

> *"Data engineering with SQL is about moving data reliably from where it is to where it needs to be, in the shape it needs to be in."*

---

## What You Will Learn
- What data engineering means and where SQL fits
- Staging tables and how raw data lands
- ETL vs ELT — the two main approaches
- Transforming data: cleaning, reshaping, aggregating
- Building a simple data warehouse schema
- Incremental loads — only processing new data
- Slowly changing dimensions

---

## What Is Data Engineering?

A data engineer's job is to make data available, reliable, and ready to use. The typical flow looks like this:

```
Source Systems          Pipeline           Data Warehouse
┌─────────────┐        ┌──────────┐       ┌─────────────┐
│ PostgreSQL  │──────▶ │ Extract  │──────▶│ Staging     │
│ MySQL       │        │ Transform│       │ Tables      │
│ CSV files   │        │ Load     │       │             │
│ APIs        │        └──────────┘       │ Fact Tables │
└─────────────┘                           │ Dim Tables  │
                                          └─────────────┘
                                                 │
                                         BI tools, analysts
```

SQL is used at every stage of this process.

---

## Staging Tables — Where Raw Data Lands

When data arrives from an external system, you load it into a **staging table** first. Staging tables hold the raw, unvalidated data before you clean and transform it.

```sql
-- Create a staging table to receive raw CSV data
CREATE TABLE stg_orders_raw (
    row_id          SERIAL,
    order_id_raw    TEXT,
    customer_email  TEXT,
    product_sku     TEXT,
    quantity_raw    TEXT,         -- raw, might be '2' or '2.0' or null
    price_raw       TEXT,
    order_date_raw  TEXT,
    loaded_at       TIMESTAMP DEFAULT NOW()
);

-- Load from a CSV (PostgreSQL COPY command)
COPY stg_orders_raw (order_id_raw, customer_email, product_sku, quantity_raw, price_raw, order_date_raw)
FROM '/data/orders_2024_11.csv'
WITH (FORMAT csv, HEADER true);

-- Check what came in
SELECT * FROM stg_orders_raw LIMIT 10;

-- Check for problems
SELECT
    COUNT(*) AS total_rows,
    COUNT(order_id_raw) AS has_order_id,
    COUNT(customer_email) AS has_email,
    COUNT(quantity_raw) AS has_quantity,
    SUM(CASE WHEN quantity_raw ~ '^\d+$' THEN 0 ELSE 1 END) AS invalid_quantity
FROM stg_orders_raw;
```

---

## ETL — Extract, Transform, Load

In ETL, you transform data before loading it into the target.

```sql
-- Step 1: Extract — read from staging
-- Step 2: Transform — clean, cast, join
-- Step 3: Load — insert into the clean target table

INSERT INTO orders (order_id, customer_id, product_id, quantity, unit_price, order_date)
SELECT
    stg.order_id_raw::INTEGER,
    c.customer_id,
    p.product_id,
    stg.quantity_raw::INTEGER,
    stg.price_raw::DECIMAL(10,2),
    stg.order_date_raw::DATE
FROM stg_orders_raw stg
JOIN customers c ON c.email = stg.customer_email
JOIN products p ON p.sku = stg.product_sku
WHERE stg.order_id_raw ~ '^\d+$'          -- only valid integer IDs
  AND stg.quantity_raw ~ '^\d+$'          -- only valid quantities
  AND stg.price_raw ~ '^\d+\.?\d*$'       -- only valid prices
  AND stg.order_date_raw ~ '^\d{4}-\d{2}-\d{2}$'  -- valid date format
ON CONFLICT (order_id) DO NOTHING;         -- skip duplicates
```

---

## ELT — Extract, Load, Transform

In ELT (common in cloud data warehouses like BigQuery and Snowflake), you load raw data first, then transform inside the warehouse using SQL.

```sql
-- ELT Step 1: Load raw data into warehouse (done by ingestion tool)
-- (data is in stg_orders_raw already)

-- ELT Step 2: Transform inside the warehouse using a CREATE TABLE AS
CREATE TABLE orders_clean AS
SELECT
    order_id_raw::INTEGER                   AS order_id,
    LOWER(TRIM(customer_email))             AS customer_email,
    UPPER(TRIM(product_sku))                AS product_sku,
    quantity_raw::INTEGER                   AS quantity,
    price_raw::DECIMAL(10,2)                AS unit_price,
    order_date_raw::DATE                    AS order_date,
    quantity_raw::INTEGER * price_raw::DECIMAL(10,2) AS line_total,
    loaded_at
FROM stg_orders_raw
WHERE order_id_raw IS NOT NULL
  AND customer_email LIKE '%@%'
  AND quantity_raw ~ '^\d+$';

-- Create indexes on the clean table
CREATE INDEX ON orders_clean (order_date);
CREATE INDEX ON orders_clean (customer_email);
```

---

## Data Warehouse Schema

A data warehouse organizes data into **fact tables** (events) and **dimension tables** (context).

```sql
-- DIMENSION TABLE: customers (slowly changing)
CREATE TABLE dim_customers (
    customer_key    SERIAL PRIMARY KEY,     -- surrogate key (warehouse key)
    customer_id     INTEGER NOT NULL,       -- natural key (from source system)
    first_name      VARCHAR(100),
    last_name       VARCHAR(100),
    email           VARCHAR(200),
    country         VARCHAR(100),
    city            VARCHAR(100),
    valid_from      DATE NOT NULL,
    valid_to        DATE,                   -- NULL = currently active
    is_current      BOOLEAN DEFAULT TRUE
);

-- DIMENSION TABLE: products
CREATE TABLE dim_products (
    product_key     SERIAL PRIMARY KEY,
    product_id      INTEGER NOT NULL,
    product_name    VARCHAR(200),
    category        VARCHAR(100),
    unit            VARCHAR(50),
    valid_from      DATE NOT NULL,
    valid_to        DATE,
    is_current      BOOLEAN DEFAULT TRUE
);

-- DIMENSION TABLE: dates (pre-populated for every day)
CREATE TABLE dim_date (
    date_key        INTEGER PRIMARY KEY,    -- e.g. 20241115
    full_date       DATE NOT NULL,
    day_of_week     INTEGER,                -- 1=Mon, 7=Sun
    day_name        VARCHAR(10),
    month_num       INTEGER,
    month_name      VARCHAR(10),
    quarter         INTEGER,
    year            INTEGER,
    is_weekend      BOOLEAN
);

-- FACT TABLE: orders (one row per order line)
CREATE TABLE fact_order_lines (
    order_line_key  SERIAL PRIMARY KEY,
    order_id        INTEGER,
    order_date_key  INTEGER REFERENCES dim_date(date_key),
    customer_key    INTEGER REFERENCES dim_customers(customer_key),
    product_key     INTEGER REFERENCES dim_products(product_key),
    quantity        INTEGER,
    unit_price      DECIMAL(10,2),
    line_total      DECIMAL(12,2),
    discount_amount DECIMAL(10,2) DEFAULT 0,
    net_total       DECIMAL(12,2)
);
```

---

## Populating the Date Dimension

```sql
-- Generate a date dimension for 2020-2030
INSERT INTO dim_date (date_key, full_date, day_of_week, day_name, month_num, month_name, quarter, year, is_weekend)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER                AS date_key,
    d::DATE                                        AS full_date,
    EXTRACT(ISODOW FROM d)::INTEGER                AS day_of_week,
    TO_CHAR(d, 'Day')                              AS day_name,
    EXTRACT(MONTH FROM d)::INTEGER                 AS month_num,
    TO_CHAR(d, 'Month')                            AS month_name,
    EXTRACT(QUARTER FROM d)::INTEGER               AS quarter,
    EXTRACT(YEAR FROM d)::INTEGER                  AS year,
    EXTRACT(ISODOW FROM d) IN (6, 7)               AS is_weekend
FROM generate_series('2020-01-01'::DATE, '2030-12-31'::DATE, '1 day') AS d;
```

---

## Incremental Loads — Only Processing New Data

Loading everything every time is slow and expensive. Incremental loads only process what's new.

```sql
-- Track the last load time in a metadata table
CREATE TABLE etl_log (
    table_name      TEXT PRIMARY KEY,
    last_loaded_at  TIMESTAMP,
    rows_loaded     INTEGER,
    load_status     TEXT
);

-- Insert only records newer than the last load
INSERT INTO fact_order_lines (order_id, order_date_key, customer_key, product_key, quantity, unit_price, line_total)
SELECT
    o.order_id,
    TO_CHAR(o.order_date, 'YYYYMMDD')::INTEGER AS order_date_key,
    dc.customer_key,
    dp.product_key,
    oi.quantity,
    oi.unit_price,
    oi.subtotal
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN dim_customers dc ON o.customer_id = dc.customer_id AND dc.is_current = TRUE
JOIN dim_products dp ON oi.product_id = dp.product_id AND dp.is_current = TRUE
WHERE o.created_at > (
    SELECT COALESCE(MAX(last_loaded_at), '1900-01-01')
    FROM etl_log
    WHERE table_name = 'fact_order_lines'
);

-- Update the log
INSERT INTO etl_log (table_name, last_loaded_at, rows_loaded, load_status)
VALUES ('fact_order_lines', NOW(), @@ROW_COUNT, 'success')
ON CONFLICT (table_name) DO UPDATE
SET last_loaded_at = NOW(), load_status = 'success';
```

---

## Slowly Changing Dimensions (SCD Type 2)

When a customer moves cities, do you overwrite the old city or keep both? SCD Type 2 keeps history.

```sql
-- When a customer's data changes, expire the old record and insert a new one
UPDATE dim_customers
SET valid_to = CURRENT_DATE - 1,
    is_current = FALSE
WHERE customer_id = 42
  AND is_current = TRUE;

-- Insert the new version
INSERT INTO dim_customers (customer_id, first_name, last_name, email, country, city, valid_from, is_current)
VALUES (42, 'Amina', 'Nalwanga', 'amina@email.com', 'Uganda', 'Entebbe', CURRENT_DATE, TRUE);

-- Now you can see the full history for customer 42
SELECT customer_id, city, valid_from, valid_to, is_current
FROM dim_customers
WHERE customer_id = 42
ORDER BY valid_from;
```

---

## Common Data Quality Checks

```sql
-- Check 1: Orphaned records (order items without a matching order)
SELECT COUNT(*) AS orphaned_items
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Check 2: Duplicate primary keys
SELECT order_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check 3: Future dates (data entry errors)
SELECT COUNT(*) AS future_orders
FROM orders
WHERE order_date > CURRENT_DATE;

-- Check 4: Negative amounts (should be impossible)
SELECT COUNT(*) AS negative_amounts
FROM orders
WHERE total_amount < 0;

-- Check 5: Referential integrity
SELECT COUNT(*) AS orders_with_invalid_customer
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
```

---

## A Simple Pipeline in SQL

```sql
-- Full daily ETL pipeline as a transaction
BEGIN;

-- Step 1: Clear staging
TRUNCATE TABLE stg_orders_raw;

-- Step 2: Load raw data (this would be done by your ingestion tool)
-- COPY stg_orders_raw FROM '...';

-- Step 3: Insert new clean records
INSERT INTO orders (order_id, customer_id, total_amount, order_date)
SELECT DISTINCT
    stg.order_id_raw::INTEGER,
    c.customer_id,
    stg.price_raw::DECIMAL(10,2),
    stg.order_date_raw::DATE
FROM stg_orders_raw stg
JOIN customers c ON LOWER(c.email) = LOWER(stg.customer_email)
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.order_id = stg.order_id_raw::INTEGER
);

-- Step 4: Log success
INSERT INTO etl_log (table_name, last_loaded_at, load_status)
VALUES ('orders', NOW(), 'success')
ON CONFLICT (table_name) DO UPDATE SET last_loaded_at = NOW(), load_status = 'success';

COMMIT;
```

---

## Practice Exercises

1. Create a staging table for a `products` feed. Include columns for name, price, category, and stock. Write a validation query that flags rows where price is negative or stock is null.
2. Write an incremental insert that loads only orders from the last 24 hours into a `fact_orders` table.
3. Write a SCD Type 2 update for the `dim_products` table when a product's price changes.
4. Write a query that detects duplicate orders (same customer, same date, same amount) in the staging table.
5. Build a simple date dimension that covers 2024 and 2025 with at minimum: date_key, full_date, month_num, year, is_weekend.

---

## Next: [Chapter 11 — SQL for Web Applications](../11-sql-for-web-applications/README.md)
