# Chapter 16 — Memory and Efficiency

> *"A query that spills to disk is like a person who runs out of desk space and starts using the floor. It still works, but it is much slower."*

---

## What You Will Learn
- How PostgreSQL uses memory for queries
- What memory spills are and how to spot them
- Efficient patterns for large datasets
- Streaming vs buffering
- Efficient aggregation
- Batch processing large tables

---

## How PostgreSQL Uses Memory

PostgreSQL allocates memory from two settings:

- `shared_buffers` — shared cache for all connections (usually 25% of RAM)
- `work_mem` — memory per sort/hash operation per query

When a sort or hash join needs more memory than `work_mem` allows, it spills to disk. Disk is 100-1000x slower than memory.

```sql
-- Check current settings
SHOW work_mem;
SHOW shared_buffers;

-- Temporarily increase work_mem for one session
SET work_mem = '256MB';

-- Now run the heavy query
SELECT customer_id, SUM(total_amount) FROM orders GROUP BY customer_id ORDER BY 2 DESC;

-- Reset to default
RESET work_mem;
```

---

## Spotting Memory Spills in EXPLAIN

```sql
EXPLAIN ANALYZE
SELECT customer_id, SUM(total_amount)
FROM orders
GROUP BY customer_id
ORDER BY 2 DESC;

-- If you see this, the sort spilled to disk:
-- Sort  (cost=... actual time=... rows=... loops=1)
--   Sort Method: external merge  Disk: 4896kB   ← DISK SPILL
--
-- vs this (in memory):
--   Sort Method: quicksort  Memory: 512kB      ← IN MEMORY (fast)
```

---

## Pagination Instead of Fetching Everything

Never pull millions of rows at once if you can process them in batches.

```sql
-- BAD: fetches all 5 million rows into memory at once
SELECT * FROM orders;

-- GOOD: process in pages of 10,000
-- Page 1
SELECT * FROM orders ORDER BY order_id LIMIT 10000 OFFSET 0;
-- Page 2
SELECT * FROM orders ORDER BY order_id LIMIT 10000 OFFSET 10000;
-- ...continue until no rows returned

-- BETTER: cursor-based (avoids offset performance issue)
-- Declare a cursor (PostgreSQL)
BEGIN;
DECLARE order_cursor CURSOR FOR SELECT * FROM orders ORDER BY order_id;
FETCH 10000 FROM order_cursor;
FETCH 10000 FROM order_cursor;
-- ... repeat until empty
COMMIT;
```

---

## Efficient Aggregation Patterns

```sql
-- SLOW: GROUP BY with many columns creates a large intermediate result
SELECT
    customer_id, order_date, product_id,
    SUM(total_amount), COUNT(*), AVG(total_amount)
FROM orders
GROUP BY customer_id, order_date, product_id;

-- BETTER: pre-filter before aggregating
SELECT
    customer_id, order_date, product_id,
    SUM(total_amount), COUNT(*), AVG(total_amount)
FROM orders
WHERE order_date >= '2024-01-01'  -- ← filter first, reduces rows to aggregate
GROUP BY customer_id, order_date, product_id;

-- EVEN BETTER: if you only need the total per customer per month
SELECT
    customer_id,
    DATE_TRUNC('month', order_date) AS month,
    SUM(total_amount) AS monthly_total
FROM orders
WHERE order_date >= '2024-01-01'
GROUP BY customer_id, DATE_TRUNC('month', order_date);
-- Far fewer groups, less memory
```

---

## Avoid DISTINCT When Possible

`DISTINCT` sorts all rows to remove duplicates — memory intensive.

```sql
-- Uses a sort (memory intensive on large results)
SELECT DISTINCT customer_id FROM orders;

-- Better: EXISTS check or GROUP BY
SELECT customer_id FROM orders GROUP BY customer_id;

-- Better still: if you need to find customers who have ordered, use EXISTS
SELECT customer_id FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);
```

---

## LIMIT Early — Filter Before Processing

```sql
-- SLOW: computes aggregates for ALL customers then takes top 10
SELECT customer_id, SUM(total_amount) AS total
FROM orders
GROUP BY customer_id
ORDER BY total DESC;

-- FAST: same — LIMIT applies after GROUP BY (SQL evaluates ORDER BY + LIMIT last)
-- Actually both are equivalent in this case. The optimizer handles it.
-- The key is: put your filters (WHERE) before GROUP BY, not after.

-- SLOW: getting the last order for each customer with a correlated subquery
SELECT customer_id,
       (SELECT MAX(order_date) FROM orders o2 WHERE o2.customer_id = o.customer_id)
FROM customers c;

-- FAST: window function (one pass through orders)
SELECT DISTINCT ON (customer_id) customer_id, order_date, total_amount
FROM orders
ORDER BY customer_id, order_date DESC;
```

---

## Batch Updates and Deletes

Deleting or updating millions of rows in one statement locks the table and uses lots of memory.

```sql
-- BAD: locks the entire table for the duration
DELETE FROM logs WHERE created_at < '2023-01-01';

-- GOOD: delete in batches
DO $$
DECLARE
    deleted INTEGER;
BEGIN
    LOOP
        DELETE FROM logs
        WHERE log_id IN (
            SELECT log_id FROM logs
            WHERE created_at < '2023-01-01'
            LIMIT 10000
        );
        GET DIAGNOSTICS deleted = ROW_COUNT;
        EXIT WHEN deleted = 0;
        PERFORM pg_sleep(0.1);  -- brief pause to let other queries through
    END LOOP;
END $$;
```

---

## Using Materialized CTEs for Repeated Computations

```sql
-- BAD: this subquery may be computed twice
SELECT *
FROM (
    SELECT customer_id, SUM(total_amount) AS total FROM orders GROUP BY customer_id
) customer_totals
WHERE total > 100000
UNION ALL
SELECT *
FROM (
    SELECT customer_id, SUM(total_amount) AS total FROM orders GROUP BY customer_id
) customer_totals
WHERE total < 1000;

-- GOOD: compute once, reference twice
WITH customer_totals AS MATERIALIZED (
    SELECT customer_id, SUM(total_amount) AS total
    FROM orders
    GROUP BY customer_id
)
SELECT * FROM customer_totals WHERE total > 100000
UNION ALL
SELECT * FROM customer_totals WHERE total < 1000;
```

---

## Avoid Wide Rows in Hot Tables

```sql
-- SLOW to scan: a table with 50 columns including large TEXT fields
-- Every query reads ALL columns even if you need 3

-- Pattern: separate rarely-used large data
CREATE TABLE orders (
    order_id     SERIAL PRIMARY KEY,
    customer_id  INTEGER,
    total_amount DECIMAL(10,2),
    status       VARCHAR(20),
    order_date   DATE
    -- no large text columns here
);

CREATE TABLE order_details (
    order_id      INTEGER PRIMARY KEY REFERENCES orders(order_id),
    shipping_addr TEXT,
    notes         TEXT,
    internal_memo TEXT
    -- large, rarely-needed columns live here
);

-- Most queries only touch orders, which is narrow and fast to scan
-- Only queries that need notes or addresses touch order_details
```

---

## Practice Exercises

1. Run EXPLAIN ANALYZE on a GROUP BY query over a large dataset. Look for "Sort Method: external merge Disk" — what does this tell you, and how would you address it?
2. Rewrite this query to use cursor-based pagination instead of OFFSET:
   ```sql
   SELECT * FROM events ORDER BY created_at DESC LIMIT 100 OFFSET 50000;
   ```
3. You need to delete all rows from a `logs` table older than 90 days. The table has 100 million rows. Write a batch delete that processes 50,000 rows at a time.
4. A report query computes the same CTE three times in the same query. Rewrite it to use `WITH ... AS MATERIALIZED` to compute it once.

---

## Next: [Chapter 17 — Transactions and ACID](../17-transactions-acid/README.md)
