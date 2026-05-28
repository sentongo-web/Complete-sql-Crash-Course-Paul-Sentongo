# Chapter 29 — Interview Preparation

> *"SQL interviews test whether you can think in sets, not loops. Practice until set-based thinking is natural."*

---

## How SQL Interviews Work

Most SQL interviews have three parts:
1. Conceptual questions (what is a primary key, explain JOINs)
2. Write a query (given a schema, write SQL to answer a business question)
3. Optimize a query (here is a slow query, make it faster)

This chapter covers all three.

---

## Part 1: Conceptual Questions

**Q: What is the difference between WHERE and HAVING?**

WHERE filters rows before grouping. HAVING filters groups after GROUP BY.

```sql
-- WHERE: runs before GROUP BY
SELECT country, COUNT(*) FROM customers
WHERE is_active = TRUE           -- filter rows first
GROUP BY country;

-- HAVING: runs after GROUP BY
SELECT country, COUNT(*) FROM customers
GROUP BY country
HAVING COUNT(*) > 5;            -- filter groups after counting
```

---

**Q: What is the difference between INNER JOIN and LEFT JOIN?**

INNER JOIN returns only rows that have a match in both tables. LEFT JOIN returns all rows from the left table, with NULLs for missing matches on the right.

```sql
-- INNER JOIN: only customers who have orders
SELECT c.first_name, o.order_id
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- LEFT JOIN: all customers, even those with no orders
SELECT c.first_name, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;
-- customers with no orders have order_id = NULL
```

---

**Q: What is a primary key? What is a foreign key?**

A primary key uniquely identifies each row in a table. It must be unique and not NULL. A foreign key in one table references the primary key of another table, establishing a relationship.

---

**Q: What is a CTE?**

A CTE (Common Table Expression) is a named subquery defined with the WITH keyword. It improves readability and can be referenced multiple times in the same query.

```sql
WITH top_customers AS (
    SELECT customer_id, SUM(total_amount) AS total
    FROM orders GROUP BY customer_id
)
SELECT c.first_name, tc.total
FROM customers c JOIN top_customers tc ON c.customer_id = tc.customer_id
WHERE tc.total > 100000;
```

---

**Q: What is a window function? How does it differ from GROUP BY?**

A window function calculates across a set of rows related to the current row, without collapsing rows. GROUP BY collapses rows into one row per group.

```sql
-- GROUP BY: 1 row per customer
SELECT customer_id, SUM(total_amount) FROM orders GROUP BY customer_id;

-- Window function: keeps all rows, adds the sum alongside each
SELECT customer_id, order_id, total_amount,
       SUM(total_amount) OVER (PARTITION BY customer_id) AS customer_total
FROM orders;
```

---

**Q: What are ACID properties?**

- Atomicity: all operations in a transaction succeed or all fail
- Consistency: database goes from one valid state to another
- Isolation: transactions don't see each other's in-progress changes
- Durability: committed data is permanently saved

---

**Q: What is database normalization?**

Normalization is the process of organizing data to reduce redundancy. 1NF ensures one value per cell and unique rows. 2NF ensures all non-key columns depend on the entire primary key. 3NF ensures no non-key column depends on another non-key column.

---

**Q: What is an index and when would you use one?**

An index is a data structure that speeds up queries by providing fast access to rows. Use indexes on columns that appear frequently in WHERE clauses, JOIN conditions, and ORDER BY. Do not index every column — indexes slow down writes.

---

**Q: What is the difference between DELETE, TRUNCATE, and DROP?**

- DELETE removes specific rows (can use WHERE, can be rolled back)
- TRUNCATE removes all rows quickly (cannot use WHERE, minimal logging)
- DROP removes the table itself (structure and all data gone)

---

## Part 2: Write-a-Query Problems

These are the most common interview question types. Practice until you can write them without thinking.

---

### Problem 1: Nth Record

**Find the second highest salary in the employees table.**

```sql
-- Method 1: subquery
SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Method 2: LIMIT/OFFSET
SELECT DISTINCT salary FROM employees ORDER BY salary DESC LIMIT 1 OFFSET 1;

-- Method 3: DENSE_RANK (handles ties correctly)
SELECT salary FROM (
    SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS rk FROM employees
) t WHERE rk = 2;
```

---

### Problem 2: Duplicates

**Find all emails that appear more than once in the customers table.**

```sql
SELECT email, COUNT(*) AS occurrences
FROM customers
GROUP BY email
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;
```

**Delete duplicate rows, keeping only one.**

```sql
-- Keep the one with the lowest customer_id (earliest inserted)
DELETE FROM customers
WHERE customer_id NOT IN (
    SELECT MIN(customer_id) FROM customers GROUP BY email
);
```

---

### Problem 3: Customers Who Never Ordered

**Find all customers who have never placed an order.**

```sql
-- Method 1: LEFT JOIN with IS NULL
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Method 2: NOT IN
SELECT customer_id, first_name, last_name
FROM customers
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM orders);

-- Method 3: NOT EXISTS
SELECT customer_id, first_name, last_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id
);
```

---

### Problem 4: Running Total

**Show cumulative revenue by order date.**

```sql
SELECT
    order_date::DATE AS date,
    SUM(total_amount) AS daily_revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY order_date::DATE) AS running_total
FROM orders
GROUP BY order_date::DATE
ORDER BY order_date::DATE;
```

---

### Problem 5: Rank Within Groups

**Rank employees within each department by salary.**

```sql
SELECT
    first_name,
    last_name,
    department,
    salary,
    RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rank_in_dept
FROM employees
ORDER BY department, rank_in_dept;
```

---

### Problem 6: Most Recent Record Per Group

**Get the most recent order for each customer.**

```sql
-- Method 1: ROW_NUMBER (most reliable)
SELECT customer_id, order_id, order_date, total_amount
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn
    FROM orders
) t WHERE rn = 1;

-- Method 2: DISTINCT ON (PostgreSQL only)
SELECT DISTINCT ON (customer_id) customer_id, order_id, order_date, total_amount
FROM orders
ORDER BY customer_id, order_date DESC;
```

---

### Problem 7: Year-Over-Year Comparison

**Show each month's revenue and compare to the same month last year.**

```sql
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', order_date)::DATE AS month,
        SUM(total_amount) AS revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    month,
    revenue,
    LAG(revenue, 12) OVER (ORDER BY month) AS same_month_last_year,
    ROUND(
        (revenue - LAG(revenue, 12) OVER (ORDER BY month)) /
        NULLIF(LAG(revenue, 12) OVER (ORDER BY month), 0) * 100, 1
    ) AS yoy_growth_pct
FROM monthly
ORDER BY month;
```

---

### Problem 8: Consecutive Days

**Find customers who placed orders on at least 3 consecutive days.**

```sql
WITH ordered AS (
    SELECT customer_id, order_date,
           order_date - ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date)::INTEGER AS grp
    FROM (SELECT DISTINCT customer_id, order_date::DATE FROM orders) t
)
SELECT customer_id, MIN(order_date) AS streak_start, MAX(order_date) AS streak_end, COUNT(*) AS days
FROM ordered
GROUP BY customer_id, grp
HAVING COUNT(*) >= 3
ORDER BY days DESC;
```

---

### Problem 9: Self-Join

**Find pairs of customers from the same country.**

```sql
SELECT a.first_name || ' ' || a.last_name AS customer_a,
       b.first_name || ' ' || b.last_name AS customer_b,
       a.country
FROM customers a
JOIN customers b ON a.country = b.country AND a.customer_id < b.customer_id
ORDER BY a.country, customer_a;
```

---

### Problem 10: Percentage of Total

**What percentage of total revenue does each category contribute?**

```sql
SELECT
    cat.category_name,
    SUM(oi.subtotal) AS category_revenue,
    ROUND(
        SUM(oi.subtotal) / SUM(SUM(oi.subtotal)) OVER () * 100, 1
    ) AS pct_of_total
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY category_revenue DESC;
```

---

## Part 3: Optimization Questions

**Q: This query is slow. How would you improve it?**

```sql
-- Slow query
SELECT * FROM orders WHERE YEAR(order_date) = 2024;
```

```sql
-- Fix: use range comparison instead of function on column
SELECT * FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';
-- Create an index: CREATE INDEX ON orders (order_date);
```

---

**Q: What index would you add for this query?**

```sql
SELECT customer_id, total_amount
FROM orders
WHERE status = 'completed'
  AND order_date >= '2024-01-01'
ORDER BY total_amount DESC;
```

```sql
-- Composite index on the filter columns
CREATE INDEX ON orders (status, order_date, total_amount);
-- Or: (status, order_date) — the ORDER BY may not need to be indexed
```

---

## Common Interview Mistakes to Avoid

1. Forgetting to handle NULLs — always check if a column can be NULL before comparing
2. Not reading the question carefully — "at least 2" vs "exactly 2" vs "more than 2"
3. Writing correlated subqueries where a JOIN would do (much slower)
4. Forgetting GROUP BY rules — every non-aggregated SELECT column must be in GROUP BY
5. Using = NULL instead of IS NULL
6. Returning all columns with SELECT * in a performance context

---

## Practice Problems (Try Before Looking at Solutions)

1. Find the top 3 products by total revenue in each category.
2. Find all customers whose total spending is above the average spending across all customers.
3. Calculate the 7-day rolling average of daily order count.
4. Find products that were sold in November 2024 but not in October 2024.
5. For each store, find the month with the highest revenue.

---

## Next: [Chapter 30 — Capstone Projects](../30-capstone-projects/README.md)
