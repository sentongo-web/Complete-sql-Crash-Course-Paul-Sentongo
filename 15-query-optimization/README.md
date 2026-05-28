# Chapter 15 — Query Optimization

> *"A slow query is not always wrong — it is often right but inefficient. Optimization is about finding the fastest path to the same correct answer."*

---

## What You Will Learn
- How the query planner works
- Reading EXPLAIN ANALYZE output
- The most common slow query patterns
- How to rewrite slow queries
- Avoiding common performance traps
- Practical optimization checklist

---

## How the Database Executes a Query

When you write SQL, the database does not execute it as written. It goes through a planner that finds the most efficient execution plan:

```
Your SQL
   │
   ▼
Parser (check syntax)
   │
   ▼
Planner / Optimizer (find the best plan)
   │  ← considers indexes, table sizes, statistics
   ▼
Executor (actually fetch the data)
   │
   ▼
Results
```

You can see the plan the optimizer chose with `EXPLAIN`.

---

## Reading EXPLAIN ANALYZE

```sql
EXPLAIN ANALYZE
SELECT c.first_name, c.last_name, COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY order_count DESC;
```

Example output:
```
Sort  (cost=245.32..248.82 rows=1400 width=54) (actual time=12.3..12.5 rows=20 loops=1)
  Sort Key: (count(o.order_id)) DESC
  ->  HashAggregate  (cost=169.00..183.50 rows=1400 width=54) (actual time=10.1..11.2 rows=20 loops=1)
        Group Key: c.customer_id
        ->  Hash Left Join  (cost=20.00..154.50 rows=3000 width=46) (actual time=0.8..8.5 rows=3000 loops=1)
              Hash Cond: (o.customer_id = c.customer_id)
              ->  Seq Scan on orders  (cost=0.00..90.00 rows=3000 width=8) (actual time=0.1..2.4 rows=3000 loops=1)
              ->  Hash  (cost=14.00..14.00 rows=480 width=42) (actual time=0.5..0.5 rows=20 loops=1)
                    ->  Seq Scan on customers  (cost=0.00..14.00 rows=20 width=42) (actual time=0.1..0.2 rows=20 loops=1)

Planning Time: 0.5 ms
Execution Time: 12.8 ms
```

Key things to look for:
- `Seq Scan` on a large table — often means a missing index
- High `actual time` relative to the total
- `rows=` estimate vs actual — large differences mean stale statistics
- `loops=` — a nested loop with many loops can be slow

---

## Pattern 1: SELECT * When You Only Need Some Columns

```sql
-- SLOW: reads all columns from disk even if you only need 2
SELECT * FROM orders WHERE customer_id = 1;

-- FAST: reads only the columns you need
SELECT order_id, order_date, total_amount FROM orders WHERE customer_id = 1;
```

This matters most for wide tables with TEXT or JSON columns.

---

## Pattern 2: Missing Index on Join/Filter Column

```sql
-- SLOW: sequential scan on orders (5 million rows) to find one customer's orders
SELECT * FROM orders WHERE customer_id = 4281;

-- Check the plan:
EXPLAIN SELECT * FROM orders WHERE customer_id = 4281;
-- If you see "Seq Scan on orders" — add an index

CREATE INDEX ON orders (customer_id);
-- Now it uses: Index Scan using idx... (fast)
```

---

## Pattern 3: Functions on Indexed Columns

```sql
-- SLOW: the function breaks the index
SELECT * FROM orders WHERE EXTRACT(YEAR FROM order_date) = 2024;
SELECT * FROM customers WHERE UPPER(email) = 'AMINA@EMAIL.COM';
SELECT * FROM products WHERE LENGTH(product_name) > 20;

-- FAST: rewrite to avoid the function on the column
SELECT * FROM orders
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';

SELECT * FROM customers
WHERE email = LOWER('AMINA@EMAIL.COM');   -- apply function to the literal, not the column

-- OR: use a functional index if you can't change the query
CREATE INDEX ON customers (UPPER(email));
SELECT * FROM customers WHERE UPPER(email) = 'AMINA@EMAIL.COM';   -- now uses the index
```

---

## Pattern 4: N+1 Queries

N+1 is a pattern that shows up mostly in application code but is worth understanding.

```python
# BAD: N+1 pattern (1 query to get customers, then N queries for each customer's orders)
customers = db.execute("SELECT * FROM customers")
for customer in customers:
    orders = db.execute(f"SELECT * FROM orders WHERE customer_id = {customer.id}")
    # This runs 1 + N queries (e.g., 500 queries for 500 customers)

# GOOD: single query with JOIN
result = db.execute("""
    SELECT c.customer_id, c.first_name, o.order_id, o.total_amount
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
""")
```

---

## Pattern 5: OR Instead of UNION / IN

```sql
-- Can be slow on large tables — OR prevents index use in some databases
SELECT * FROM orders
WHERE customer_id = 1
   OR customer_id = 2
   OR customer_id = 3;

-- FASTER: IN clause
SELECT * FROM orders WHERE customer_id IN (1, 2, 3);

-- For very different conditions, UNION ALL can be faster
SELECT * FROM orders WHERE customer_id = 1
UNION ALL
SELECT * FROM orders WHERE status = 'cancelled' AND total_amount > 100000;
-- Each sub-query can use its own index
```

---

## Pattern 6: COUNT(*) vs COUNT(column)

```sql
-- Both work, but COUNT(*) is usually faster
-- COUNT(*) counts rows, COUNT(col) skips NULLs (requires checking each value)
SELECT COUNT(*) FROM orders;               -- fast
SELECT COUNT(discount_amount) FROM orders; -- slightly slower (checks for NULL)
```

---

## Pattern 7: Correlated Subquery Instead of JOIN

```sql
-- SLOW: correlated subquery runs once per row
SELECT
    customer_id,
    (SELECT SUM(total_amount) FROM orders WHERE customer_id = c.customer_id) AS total_spent
FROM customers c;

-- FAST: join once
SELECT
    c.customer_id,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

---

## Pattern 8: Large OFFSET for Pagination

```sql
-- SLOW: for large offsets, the database still reads and discards 100,000 rows
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10 OFFSET 100000;

-- FAST: cursor-based pagination (use the last seen value as a cursor)
-- First page:
SELECT * FROM orders ORDER BY order_date DESC, order_id DESC LIMIT 10;

-- Next page (use the last row's values):
SELECT * FROM orders
WHERE (order_date, order_id) < ('2024-11-10', 95000)  -- values from the last row
ORDER BY order_date DESC, order_id DESC
LIMIT 10;
```

---

## Pattern 9: Stale Statistics

The query planner uses statistics about table size and data distribution to choose a plan. If statistics are stale, the planner makes bad estimates and may choose slow plans.

```sql
-- Manually update statistics for a table
ANALYZE orders;

-- Update statistics for all tables
ANALYZE;

-- Check when statistics were last updated
SELECT schemaname, tablename, last_analyze, last_autoanalyze
FROM pg_stat_user_tables
ORDER BY last_autoanalyze ASC NULLS FIRST;
```

---

## Pattern 10: Missing LIMIT on Exploratory Queries

```sql
-- SLOW: returns 5 million rows to your client
SELECT * FROM orders;

-- Always add a LIMIT when exploring
SELECT * FROM orders LIMIT 100;

-- Count rows before pulling them
SELECT COUNT(*) FROM orders;
```

---

## Practical Optimization Checklist

When a query is slow, work through this list:

1. Run `EXPLAIN ANALYZE` — understand what the database is actually doing
2. Look for sequential scans on large tables — add an index
3. Check if functions are applied to indexed columns — rewrite the filter
4. Make sure you're only selecting columns you need — remove `SELECT *`
5. Look for correlated subqueries — replace with JOINs
6. Check if statistics are fresh — run `ANALYZE`
7. Look for high row estimates vs actual — statistics might be stale
8. Check join order — are you filtering early before joining large tables?
9. Look for unnecessary sorts — do you really need `ORDER BY` here?
10. Add LIMIT to exploratory queries

---

## Example Optimization Walkthrough

```sql
-- Starting query (runs in 8 seconds on 5 million order rows):
SELECT *
FROM orders o, customers c
WHERE o.customer_id = c.customer_id
  AND EXTRACT(YEAR FROM o.order_date) = 2024
  AND UPPER(c.country) = 'UGANDA';

-- Problems identified:
-- 1. Old-style join (comma-separated tables) — fix to explicit JOIN
-- 2. EXTRACT() on order_date breaks index
-- 3. UPPER() on country breaks index
-- 4. SELECT * reads unnecessary columns

-- Optimized version (runs in 0.05 seconds):
SELECT
    o.order_id,
    o.order_date,
    o.total_amount,
    c.first_name,
    c.last_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_date >= '2024-01-01'
  AND o.order_date <  '2025-01-01'
  AND c.country = 'Uganda';        -- assuming data is stored consistently

-- Add indexes to support this query:
CREATE INDEX ON orders (order_date, customer_id);
CREATE INDEX ON customers (country, customer_id);
```

---

## Practice Exercises

1. Use EXPLAIN ANALYZE on the following query and identify what is slow:
   ```sql
   SELECT * FROM products WHERE LOWER(category) = 'beverages';
   ```
   Rewrite the query and create the appropriate index.

2. Rewrite this correlated subquery as a JOIN:
   ```sql
   SELECT product_id, product_name,
          (SELECT COUNT(*) FROM order_items WHERE product_id = p.product_id) AS times_ordered
   FROM products p;
   ```

3. This pagination query is slow at page 500. Why? Rewrite it using cursor-based pagination:
   ```sql
   SELECT * FROM orders ORDER BY order_date DESC LIMIT 20 OFFSET 10000;
   ```

4. Which of these queries will be faster, and why?
   ```sql
   -- Query A
   SELECT COUNT(*) FROM orders WHERE status = 'completed';
   -- Query B
   SELECT COUNT(order_id) FROM orders WHERE status = 'completed';
   ```

---

## Next: [Chapter 16 — Memory and Efficiency](../16-memory-optimization/README.md)
