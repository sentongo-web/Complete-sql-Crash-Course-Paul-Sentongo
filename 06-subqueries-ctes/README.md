# Chapter 06 — Subqueries & CTEs

> *"A subquery is a question inside a question. A CTE gives that inner question a name so the whole thing stays readable."*

---

## What You Will Learn
- Subqueries in WHERE, FROM, and SELECT
- Correlated subqueries
- EXISTS and NOT EXISTS
- Common Table Expressions (WITH clause)
- Recursive CTEs
- When to use subquery vs CTE vs JOIN

---

## Subqueries — A Query Inside a Query

A subquery is a SELECT statement nested inside another SQL statement. The inner query runs first, and its result is used by the outer query.

```sql
-- Who are the customers that have placed orders?
-- Method 1: Subquery in WHERE
SELECT first_name, last_name
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id     -- ← inner query runs first
    FROM orders
);

-- Equivalent with JOIN (often faster for large data):
SELECT DISTINCT c.first_name, c.last_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;
```

### Subquery in WHERE

```sql
-- Customers who spent more than the average order value
SELECT first_name, last_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    GROUP BY customer_id
    HAVING SUM(total_amount) > (SELECT AVG(total_amount) FROM orders)
);

-- Products that have never been ordered
SELECT product_name, unit_price
FROM products
WHERE product_id NOT IN (
    SELECT DISTINCT product_id FROM order_items
);

-- Orders larger than the store's average
SELECT order_id, store_id, total_amount
FROM orders o
WHERE total_amount > (
    SELECT AVG(total_amount)
    FROM orders
    WHERE store_id = o.store_id   -- ← correlated: references outer query
);
```

### Subquery in FROM (Derived Tables)

```sql
-- Customer spending summary, then filter on it
SELECT *
FROM (
    SELECT
        customer_id,
        COUNT(*) AS order_count,
        SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
) AS customer_summary          -- ← alias is required for derived tables
WHERE total_spent > 100000;

-- Monthly revenue with rank
SELECT month, revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(total_amount) AS revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
) AS monthly;
```

### Subquery in SELECT (Scalar Subqueries)

```sql
-- Show each customer with the total number of orders they've placed
SELECT
    c.first_name,
    c.last_name,
    c.country,
    (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS order_count,
    (SELECT SUM(total_amount) FROM orders o WHERE o.customer_id = c.customer_id) AS total_spent
FROM customers c
ORDER BY total_spent DESC NULLS LAST;
```

⚠️ **Performance note:** Scalar subqueries in SELECT run once per row. For large tables, a LEFT JOIN + GROUP BY is faster.

---

## EXISTS and NOT EXISTS

More efficient than IN for large datasets because EXISTS stops as soon as it finds one match.

```sql
-- Customers who have placed at least one order (EXISTS)
SELECT first_name, last_name
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
);

-- Customers who have placed NO orders (NOT EXISTS)
SELECT first_name, last_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
);

-- Products that appear in at least one order from Store 1
SELECT product_name
FROM products p
WHERE EXISTS (
    SELECT 1
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE oi.product_id = p.product_id
      AND o.store_id = 1
);
```

---

## Common Table Expressions (CTEs) — WITH Clause

A CTE is like giving a subquery a name. It makes complex queries readable, reusable, and debuggable.

```sql
-- Without CTE — hard to read
SELECT *
FROM (
    SELECT customer_id, SUM(total_amount) AS total
    FROM orders GROUP BY customer_id
) AS s
WHERE s.total > 100000;

-- With CTE — clear and readable
WITH customer_totals AS (
    SELECT customer_id, SUM(total_amount) AS total
    FROM orders
    GROUP BY customer_id
)
SELECT c.first_name, c.last_name, ct.total
FROM customer_totals ct
JOIN customers c ON ct.customer_id = c.customer_id
WHERE ct.total > 100000
ORDER BY ct.total DESC;
```

### Multiple CTEs

```sql
-- Chain CTEs together
WITH

-- Step 1: Calculate order totals per customer
customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS order_count,
        SUM(total_amount) AS lifetime_value
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),

-- Step 2: Add loyalty tier
customer_tiers AS (
    SELECT
        co.customer_id,
        co.order_count,
        co.lifetime_value,
        CASE
            WHEN co.lifetime_value >= 500000 THEN 'VIP'
            WHEN co.lifetime_value >= 200000 THEN 'Gold'
            WHEN co.lifetime_value >= 50000  THEN 'Silver'
            ELSE 'Standard'
        END AS tier
    FROM customer_orders co
)

-- Step 3: Final result joining with customers
SELECT
    c.first_name || ' ' || c.last_name  AS customer_name,
    c.country,
    ct.order_count,
    ct.lifetime_value,
    ct.tier
FROM customer_tiers ct
JOIN customers c ON ct.customer_id = c.customer_id
ORDER BY ct.lifetime_value DESC;
```

### Recursive CTE — Walking a Hierarchy

```sql
-- Walk an employee hierarchy from top to bottom
WITH RECURSIVE org_chart AS (
    -- Base case: the top-level employees (no manager)
    SELECT employee_id, first_name, last_name, manager_id, 1 AS level
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    -- Recursive case: find employees who report to the current level
    SELECT e.employee_id, e.first_name, e.last_name, e.manager_id, oc.level + 1
    FROM employees e
    JOIN org_chart oc ON e.manager_id = oc.employee_id
)
SELECT
    REPEAT('  ', level - 1) || first_name || ' ' || last_name AS name,
    level
FROM org_chart
ORDER BY level, last_name;
```

---

## When to Use Subquery vs CTE vs JOIN

| Situation | Best Choice | Why |
|---|---|---|
| Simple filter using another table's values | JOIN | Fastest, most common |
| Complex multi-step logic | CTE | Most readable |
| Re-use the same derived data twice | CTE | CTEs can be referenced multiple times |
| Check if a match exists | EXISTS | Stops at first match, efficient |
| A quick one-off inner query | Subquery in WHERE | Fine for small tables |
| Hierarchy / recursive data | Recursive CTE | Only option |

---

## Practice Exercises

1. Find all products that cost more than the average price in their category.
2. Using a CTE, show the top 3 customers by total spending with their tier (VIP/Gold/Silver/Standard).
3. Find stores that have generated more revenue than the average store revenue. Use a subquery.
4. Using NOT EXISTS, find customers who have never ordered from Store 1.
5. Write a CTE that calculates monthly revenue, then use it to find months above the average monthly revenue.

*Solutions: [solutions/chapter-06-solutions.sql](../solutions/chapter-06-solutions.sql)*

---

## 👉 Next: [Chapter 07 — Window Functions](../07-window-functions/README.md)
