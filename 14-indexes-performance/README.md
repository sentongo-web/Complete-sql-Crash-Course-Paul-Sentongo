# Chapter 14 — Indexes and Performance

> *"An index is like a book's table of contents. Without it, finding something means reading every page. With it, you jump straight to the right page."*

---

## What You Will Learn
- What an index is and how it works
- When queries are slow and why
- B-tree indexes — the most common type
- Composite indexes — indexing multiple columns
- Covering indexes — making queries index-only
- When indexes help and when they hurt
- Checking which index a query is using

---

## The Problem: Sequential Scans

Without an index, the database checks every row to find your data:

```sql
-- Table: orders with 5,000,000 rows
-- Without an index on customer_id:
SELECT * FROM orders WHERE customer_id = 4281;
-- Database reads ALL 5 million rows, checks each one: is customer_id = 4281?
-- This is called a Sequential Scan (or Full Table Scan)
-- Time: several seconds
```

With an index, the database jumps directly to the matching rows:

```sql
CREATE INDEX ON orders (customer_id);
-- Now: database looks up 4281 in the index tree, finds row locations instantly
-- Time: milliseconds
```

---

## How a B-Tree Index Works

A B-tree (Balanced Tree) index organizes values in a sorted tree structure:

```
               [4000]
              /      \
        [2000]        [6000]
       /      \      /      \
   [1000]  [3000] [5000]  [7000]
   /    \   ...   ...    ...
[100][500]
```

To find customer_id = 4281:
1. Start at root [4000] — 4281 > 4000, go right
2. [6000] — 4281 < 6000, go left
3. [5000] — 4281 < 5000, go left
4. Found the range — jump to the matching data rows

This takes a few comparisons instead of 5 million row reads.

---

## Creating Indexes

```sql
-- Basic index on one column
CREATE INDEX idx_orders_customer_id ON orders (customer_id);

-- Index on a column used for filtering
CREATE INDEX idx_orders_status ON orders (status);

-- Index on a column used for sorting
CREATE INDEX idx_orders_date ON orders (order_date DESC);

-- Unique index (also enforces uniqueness)
CREATE UNIQUE INDEX idx_customers_email ON customers (email);

-- Index on a foreign key (always a good idea)
CREATE INDEX idx_order_items_product_id ON order_items (product_id);

-- Drop an index (indexes take up disk space and slow down writes)
DROP INDEX idx_orders_status;
```

---

## Composite Indexes — Multiple Columns

A composite index covers multiple columns. The order of columns matters.

```sql
-- Composite index: useful for queries that filter on both columns
CREATE INDEX idx_orders_customer_date ON orders (customer_id, order_date DESC);

-- This index helps:
SELECT * FROM orders
WHERE customer_id = 4281
AND order_date > '2024-01-01';

-- This also helps (leading column is present):
SELECT * FROM orders WHERE customer_id = 4281;

-- This does NOT help (skips the leading column):
SELECT * FROM orders WHERE order_date > '2024-01-01';
-- The database can't use this index for date-only filters
```

**The left-prefix rule:** A composite index on (A, B, C) helps queries that filter on:
- A
- A and B
- A and B and C

But NOT queries that only filter on B, C, or B and C.

---

## Covering Indexes — Index-Only Scans

A covering index includes all columns a query needs, so the database never has to touch the actual table rows.

```sql
-- Query: find customer names for all orders over 100,000
SELECT c.first_name, c.last_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.total_amount > 100000;

-- Covering index for the orders part of this query
CREATE INDEX idx_orders_amount_customer
ON orders (total_amount, customer_id);
-- Now the database finds matching orders entirely within the index
-- (total_amount for filtering, customer_id for the join — no table read needed)
```

---

## Checking Query Plans with EXPLAIN

```sql
-- EXPLAIN shows what the database plans to do
EXPLAIN SELECT * FROM orders WHERE customer_id = 4281;

-- Output without index:
-- Seq Scan on orders  (cost=0.00..12500.00 rows=12 width=100)
--   Filter: (customer_id = 4281)
-- "Seq Scan" = reading every row (slow)

-- After creating index:
EXPLAIN SELECT * FROM orders WHERE customer_id = 4281;
-- Index Scan using idx_orders_customer_id on orders
--   Index Cond: (customer_id = 4281)
-- "Index Scan" = using the index (fast)

-- EXPLAIN ANALYZE actually runs the query and shows real times
EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 4281;
-- Planning Time: 0.1 ms
-- Execution Time: 0.3 ms
```

---

## When Indexes Help

Indexes speed up:

```sql
-- Filtering (WHERE)
SELECT * FROM orders WHERE customer_id = 4281;

-- Joining
SELECT * FROM orders o JOIN customers c ON o.customer_id = c.customer_id;

-- Sorting (ORDER BY)
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10;

-- Grouping (GROUP BY)
SELECT customer_id, COUNT(*) FROM orders GROUP BY customer_id;

-- Uniqueness checks (UNIQUE constraints)
INSERT INTO customers (email) VALUES ('amina@test.com');  -- fast uniqueness check
```

---

## When Indexes Do NOT Help

```sql
-- 1. Very small tables (just scan them — index overhead isn't worth it)
SELECT * FROM categories;   -- 10 rows — no index needed

-- 2. Low-cardinality columns (same value in most rows)
SELECT * FROM orders WHERE status = 'completed';
-- If 90% of orders are 'completed', the index returns 90% of rows anyway
-- The database may choose a sequential scan instead

-- 3. Functions on indexed columns (breaks the index)
SELECT * FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024;
-- ❌ Index on order_date is not used because of the function

-- ✅ Rewrite to use the index:
SELECT * FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';

-- 4. Leading wildcard LIKE searches
SELECT * FROM products WHERE product_name LIKE '%flour%';
-- ❌ Can't use a standard index — the % at the start means any prefix

-- ✅ Full-text search for this:
SELECT * FROM products WHERE to_tsvector('english', product_name) @@ to_tsquery('flour');
```

---

## Indexes Slow Down Writes

Every INSERT, UPDATE, and DELETE must also update every index on the table. More indexes = slower writes.

```sql
-- A table with 10 indexes:
-- INSERT: must update all 10 indexes
-- DELETE: must remove from all 10 indexes
-- UPDATE on an indexed column: must update that index

-- Rule: only create indexes that actually speed up your most important queries
-- Don't add indexes "just in case"
```

---

## Partial Indexes — Index Only Relevant Rows

```sql
-- Only index active customers (most queries only care about active customers)
CREATE INDEX idx_customers_active_email
ON customers (email)
WHERE is_active = TRUE;

-- Only index large orders (for fraud monitoring)
CREATE INDEX idx_orders_large
ON orders (total_amount DESC)
WHERE total_amount > 1000000;

-- Only index orders that haven't shipped (most queries care about pending orders)
CREATE INDEX idx_orders_pending
ON orders (order_date)
WHERE status IN ('pending', 'processing');
```

---

## Finding Missing Indexes

```sql
-- In PostgreSQL, find sequential scans on large tables (possible missing indexes)
SELECT
    schemaname,
    tablename,
    seq_scan,
    seq_tup_read,
    idx_scan,
    n_live_tup
FROM pg_stat_user_tables
WHERE seq_scan > 0
  AND n_live_tup > 10000
ORDER BY seq_scan DESC;

-- Find unused indexes (wasting disk space and slowing writes)
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan
FROM pg_stat_user_indexes
WHERE idx_scan = 0
  AND indexname NOT LIKE '%pkey%'   -- exclude primary keys
ORDER BY schemaname, tablename;
```

---

## Practical Index Strategy

For most tables, this is a good starting point:

```sql
-- 1. Primary key is automatically indexed
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,  -- index created automatically
    ...
);

-- 2. Index all foreign keys
CREATE INDEX ON orders (customer_id);
CREATE INDEX ON order_items (order_id);
CREATE INDEX ON order_items (product_id);

-- 3. Index columns you frequently filter on
CREATE INDEX ON orders (status);
CREATE INDEX ON orders (order_date DESC);

-- 4. Index columns you frequently sort on
CREATE INDEX ON products (unit_price DESC);
CREATE INDEX ON customers (last_name, first_name);

-- 5. Add composite indexes for common filter+sort combinations
CREATE INDEX ON orders (customer_id, order_date DESC);
```

---

## Practice Exercises

1. Run `EXPLAIN` on this query and identify whether it uses an index or a sequential scan. Then create the appropriate index and run `EXPLAIN` again to confirm the change:
   ```sql
   SELECT * FROM products WHERE category_id = 3 AND is_available = TRUE;
   ```

2. You have a query that filters on `status` and sorts by `created_at DESC`. What composite index would help this query? Write the CREATE INDEX statement.

3. Why does this query NOT benefit from an index on `order_date`?
   ```sql
   SELECT * FROM orders WHERE YEAR(order_date) = 2024;
   ```
   Rewrite the query so it can use the index.

4. You have a `messages` table with 10 million rows. Most queries only look at messages from the last 30 days. Write a partial index that covers only recent messages.

5. Use `pg_stat_user_indexes` to find any unused indexes on your database. What would you do with an index that has had zero scans since the server started?

---

## Next: [Chapter 15 — Query Optimization](../15-query-optimization/README.md)
