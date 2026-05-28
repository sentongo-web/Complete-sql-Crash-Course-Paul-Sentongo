# Chapter 05 — Joins Made Simple

> *"A JOIN is like merging two spreadsheets using a shared column. If both sheets have 'Customer ID', you can pull columns from both into a single result."*

---

## What You Will Learn
- INNER JOIN — the most common join
- LEFT JOIN — include all from the left
- RIGHT JOIN — include all from the right
- FULL OUTER JOIN — include everything
- CROSS JOIN — all combinations
- SELF JOIN — a table joining itself
- Joining more than two tables
- JOIN performance tips

---

## The Core Idea: Why We Join

In a well-designed database, data is spread across multiple tables. This is intentional — it avoids repetition.

**Problem:** You want to see an order with the customer's name. The `orders` table has `customer_id` but not the name. The `customers` table has the name.

**Solution:** JOIN the two tables on the shared column (`customer_id`).

```
customers                    orders
┌─────────────┬──────────┐   ┌──────────┬─────────────┬─────────┐
│ customer_id │ name     │   │ order_id │ customer_id │ amount  │
├─────────────┼──────────┤   ├──────────┼─────────────┼─────────┤
│ 1           │ Amina    │──▶│ 101      │ 1           │ 45,000  │
│ 2           │ John     │──▶│ 102      │ 2           │ 22,000  │
│ 3           │ Grace    │   │ 103      │ 1           │ 67,000  │
└─────────────┴──────────┘   └──────────┴─────────────┴─────────┘

After JOIN on customer_id:
┌──────────┬──────────┬─────────┐
│ order_id │ name     │ amount  │
├──────────┼──────────┼─────────┤
│ 101      │ Amina    │ 45,000  │
│ 102      │ John     │ 22,000  │
│ 103      │ Amina    │ 67,000  │
└──────────┴──────────┴─────────┘
```

---

## INNER JOIN — Only Rows That Match in Both Tables

```sql
-- Basic syntax
SELECT columns
FROM table_a
INNER JOIN table_b ON table_a.shared_column = table_b.shared_column;

-- Orders with customer names
SELECT
    o.order_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.payment_method
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- Products with their category names
SELECT
    p.product_name,
    cat.category_name,
    p.unit_price,
    p.stock_quantity
FROM products p
INNER JOIN categories cat ON p.category_id = cat.category_id
ORDER BY cat.category_name, p.unit_price;

-- Note: INNER JOIN is often written as just JOIN
-- These are identical:
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
FROM orders o INNER JOIN customers c ON o.customer_id = c.customer_id
```

**What gets excluded:** Any row in orders whose customer_id doesn't exist in customers. Any customer with no orders.

---

## LEFT JOIN — Keep All Left Rows

```sql
-- All customers, even those who haven't ordered
SELECT
    c.first_name,
    c.last_name,
    c.country,
    COUNT(o.order_id)       AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.country
ORDER BY total_spent DESC;

-- Products never sold (no order_items record)
SELECT p.product_name, p.unit_price
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_id IS NULL   -- ← NULL means no match in order_items
ORDER BY p.product_name;
```

**When to use LEFT JOIN:** When you want ALL rows from the left table, regardless of whether there's a match on the right.

---

## RIGHT JOIN — Keep All Right Rows

```sql
-- All stores, including any with no orders yet
SELECT
    s.store_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS revenue
FROM orders o
RIGHT JOIN stores s ON o.store_id = s.store_id
GROUP BY s.store_id, s.store_name
ORDER BY revenue DESC;
```

**Tip:** RIGHT JOIN is rare. Most people rearrange tables and use LEFT JOIN instead.

---

## FULL OUTER JOIN — Everything from Both

```sql
-- All customers AND all orders, with NULLs where there's no match
SELECT
    c.first_name,
    c.last_name,
    o.order_id,
    o.total_amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.last_name NULLS LAST;
```

**When to use:** Data reconciliation, auditing, finding mismatches in two datasets.

---

## SELF JOIN — A Table Joining Itself

The classic use case: an employee table where each employee has a manager who is also an employee.

```sql
-- Employee hierarchy
-- employees(employee_id, name, manager_id)
SELECT
    e.first_name || ' ' || e.last_name  AS employee,
    e.role,
    m.first_name || ' ' || m.last_name  AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
ORDER BY manager NULLS FIRST, employee;
```

---

## CROSS JOIN — All Combinations

```sql
-- Generate all possible store × payment method combinations
SELECT s.store_name, p.payment_type
FROM stores s
CROSS JOIN (VALUES ('cash'), ('mobile_money'), ('card')) AS p(payment_type)
ORDER BY s.store_name, p.payment_type;
-- 5 stores × 3 payment types = 15 rows
```

---

## Joining Three or More Tables

```sql
-- Full order details: customer + store + product info
SELECT
    c.first_name || ' ' || c.last_name  AS customer,
    s.store_name,
    o.order_date,
    o.payment_method,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal
FROM orders o
JOIN customers c    ON o.customer_id  = c.customer_id
JOIN stores s       ON o.store_id     = s.store_id
JOIN order_items oi ON o.order_id     = oi.order_id
JOIN products p     ON oi.product_id  = p.product_id
JOIN categories cat ON p.category_id  = cat.category_id
ORDER BY o.order_date DESC, customer;
```

---

## JOIN Performance Tips

```sql
-- ✅ Always join on indexed columns (primary/foreign keys are indexed by default)
JOIN orders o ON c.customer_id = o.customer_id   -- ✅ Both are indexed

-- ✅ Filter early using WHERE — reduces rows before JOIN
SELECT *
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_date >= '2024-11-01'  -- ← filter first, then join
  AND c.country = 'Uganda';

-- ✅ Select only the columns you need
SELECT c.first_name, o.total_amount    -- ✅ specific
-- vs SELECT c.*, o.*                  -- ❌ all columns, expensive
```

---

## Common Mistakes

```sql
-- ❌ Forgetting the ON clause — creates a CROSS JOIN accidentally
SELECT * FROM customers, orders;         -- Cartesian product! Millions of rows

-- ✅ Always specify the join condition
SELECT * FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

-- ❌ Ambiguous column name when two tables have a column with the same name
SELECT customer_id, first_name, order_date    -- Which customer_id?
FROM customers JOIN orders ON ...;

-- ✅ Prefix with table alias
SELECT c.customer_id, c.first_name, o.order_date
FROM customers c JOIN orders o ON c.customer_id = o.customer_id;
```

---

## Practice Exercises

1. Show all order items with product names, quantities, and subtotals. Include the order date.
2. Which employees have processed the most orders? Show name, role, and order count.
3. Find all customers who have NEVER placed an order (use LEFT JOIN + IS NULL).
4. Show the top 5 products by total revenue (sum of subtotals from order_items).
5. For each store, show the store name, number of employees, and total revenue.
6. Show each order with: customer name, store name, number of items in that order, and total amount.

*Solutions: [solutions/chapter-05-solutions.sql](../solutions/chapter-05-solutions.sql)*

---

## 👉 Next: [Chapter 06 — Subqueries & CTEs](../06-subqueries-ctes/README.md)
