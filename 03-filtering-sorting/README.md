# Chapter 03 — Filtering & Sorting

> *"A WHERE clause is the difference between finding a needle in a haystack and asking someone to hand you the needle."*

---

## What You Will Learn
- All WHERE operators mastered deeply
- Pattern matching with LIKE and ILIKE
- NULL handling in the real world
- Multi-condition logic with AND, OR, NOT
- ORDER BY with multiple columns and expressions
- LIMIT, OFFSET and pagination
- Real business filtering scenarios

---

## Baby-Simple Explanation

Imagine you have a big box of 10,000 receipts from a shop. Your boss asks: *"Find every receipt from October where the customer paid more than UGX 50,000."*

Without SQL, you'd read every receipt. That's slow and painful.

A **WHERE clause** is your filter — it tells the database: *"Only show me rows where these conditions are true."* The database checks every row and returns only the matching ones.

---

## The WHERE Clause — Complete Reference

### Basic Comparisons

```sql
-- Equal
SELECT * FROM customers WHERE country = 'Uganda';

-- Not equal (two ways)
SELECT * FROM products WHERE category_id != 2;
SELECT * FROM products WHERE category_id <> 2;

-- Greater/Less than
SELECT * FROM products WHERE unit_price > 10000;
SELECT * FROM products WHERE unit_price >= 10000;
SELECT * FROM orders WHERE total_amount < 50000;
SELECT * FROM orders WHERE total_amount <= 50000;
```

### BETWEEN — Ranges (Inclusive)

```sql
-- Price range (includes both endpoints)
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 5000 AND 20000;

-- Date range — orders in Q4 2024
SELECT order_id, order_date, total_amount
FROM orders
WHERE order_date BETWEEN '2024-10-01' AND '2024-12-31 23:59:59';

-- Loyalty points range
SELECT first_name, last_name, loyalty_points
FROM customers
WHERE loyalty_points BETWEEN 1000 AND 5000;
```

### IN — Match Against a List

```sql
-- Instead of writing OR many times...
-- ❌ Verbose:
WHERE country = 'Uganda' OR country = 'Kenya' OR country = 'Tanzania'

-- ✅ Clean with IN:
WHERE country IN ('Uganda', 'Kenya', 'Tanzania')

-- NOT IN — exclude a list
SELECT * FROM products
WHERE category_id NOT IN (1, 2, 9);

-- IN with subquery (advanced preview)
SELECT first_name, last_name
FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders WHERE total_amount > 100000);
```

### LIKE — Pattern Matching

The two wildcard characters:
- `%` = zero or more of any character
- `_` = exactly one of any character

```sql
-- Starts with A
SELECT * FROM customers WHERE first_name LIKE 'A%';
-- Returns: Amina, Aisha, Agnes

-- Ends with 'Oil'
SELECT * FROM products WHERE product_name LIKE '%Oil';

-- Contains 'malt' anywhere
SELECT * FROM products WHERE product_name LIKE '%malt%';

-- Exactly 4 characters
SELECT * FROM customers WHERE first_name LIKE '____';
-- Returns: John

-- Second letter is 'a'
SELECT * FROM customers WHERE first_name LIKE '_a%';
-- Returns: Samuel, Fatima

-- Case-insensitive (PostgreSQL only)
SELECT * FROM products WHERE product_name ILIKE '%oil%';
```

### IS NULL / IS NOT NULL

```sql
-- Customers with no email on file
SELECT first_name, last_name
FROM customers
WHERE email IS NULL;

-- Products with no supplier recorded
SELECT product_name
FROM products
WHERE supplier IS NULL;

-- Orders that haven't been discounted (discount is 0 or NULL)
SELECT order_id, total_amount
FROM orders
WHERE discount_amount IS NULL
   OR discount_amount = 0;

-- Fill in NULLs with a default when displaying
SELECT
    first_name,
    COALESCE(email, 'No email on file') AS email_display
FROM customers;
```

---

## AND, OR, NOT — Combining Conditions

### AND — Both Must Be True

```sql
-- Uganda customers with high loyalty
SELECT first_name, last_name, loyalty_points
FROM customers
WHERE country = 'Uganda'
  AND loyalty_points > 3000;

-- Expensive products in Beverages category
SELECT product_name, unit_price
FROM products
WHERE category_id = 2
  AND unit_price > 4000;

-- Orders in November 2024 paid by mobile money
SELECT order_id, order_date, total_amount
FROM orders
WHERE payment_method = 'mobile_money'
  AND order_date >= '2024-11-01'
  AND order_date < '2024-12-01';
```

### OR — At Least One Must Be True

```sql
-- Customers from East Africa
SELECT first_name, last_name, country
FROM customers
WHERE country = 'Uganda'
   OR country = 'Kenya'
   OR country = 'Tanzania';

-- Low stock OR unavailable products
SELECT product_name, stock_quantity, is_available
FROM products
WHERE stock_quantity < 100
   OR is_available = FALSE;
```

### NOT — Negate a Condition

```sql
-- Everyone except Ugandans
SELECT * FROM customers WHERE NOT country = 'Uganda';

-- Not in these categories
SELECT * FROM products WHERE NOT category_id IN (1, 2, 3);

-- Products not matching a pattern
SELECT * FROM products WHERE product_name NOT LIKE '%Oil%';
```

### Operator Precedence (Use Parentheses!)

SQL evaluates AND before OR. Use parentheses to be explicit:

```sql
-- ❌ Ambiguous: which AND/OR pairs together?
WHERE country = 'Uganda' OR country = 'Kenya' AND loyalty_points > 1000

-- ✅ Clear with parentheses:
WHERE (country = 'Uganda' OR country = 'Kenya') AND loyalty_points > 1000

-- Different meaning:
WHERE country = 'Uganda' OR (country = 'Kenya' AND loyalty_points > 1000)
```

---

## ORDER BY — Sorting Results

```sql
-- Single column ascending (A-Z, 0-9)
SELECT * FROM customers ORDER BY last_name ASC;

-- Single column descending (Z-A, 9-0)
SELECT * FROM products ORDER BY unit_price DESC;

-- Multiple columns — sort by country first, then name within each country
SELECT first_name, last_name, country
FROM customers
ORDER BY country ASC, last_name ASC;

-- Sort by expression — most expensive relative to cost
SELECT product_name, unit_price, cost_price,
       (unit_price - cost_price) AS profit
FROM products
ORDER BY (unit_price - cost_price) DESC;

-- Sort with NULLS handling
SELECT product_name, cost_price
FROM products
ORDER BY cost_price DESC NULLS LAST;  -- NULLs appear at the bottom
```

---

## LIMIT and OFFSET — Pagination

```sql
-- Show first 10 rows
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10;

-- Page 1 (rows 1-10)
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10 OFFSET 0;

-- Page 2 (rows 11-20)
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10 OFFSET 10;

-- Page 3 (rows 21-30)
SELECT * FROM orders ORDER BY order_date DESC LIMIT 10 OFFSET 20;

-- General formula: OFFSET = (page_number - 1) * page_size

-- Top 5 most loyal customers
SELECT first_name, last_name, loyalty_points
FROM customers
ORDER BY loyalty_points DESC
LIMIT 5;
```

---

## Real Business Queries — Retail Store

```sql
-- 1. Low stock alert: products needing reorder
SELECT product_name, stock_quantity, supplier
FROM products
WHERE stock_quantity < 150
  AND is_available = TRUE
ORDER BY stock_quantity ASC;

-- 2. High-value orders from mobile money customers
SELECT o.order_id, c.first_name || ' ' || c.last_name AS customer,
       o.order_date, o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.payment_method = 'mobile_money'
  AND o.total_amount > 50000
ORDER BY o.total_amount DESC;

-- 3. Customers we haven't heard from since October
SELECT first_name, last_name, country
FROM customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id FROM orders
    WHERE order_date >= '2024-10-01'
)
ORDER BY last_name;

-- 4. Products with a name containing common Ugandan brands
SELECT product_name, unit_price, stock_quantity
FROM products
WHERE product_name ILIKE '%mukwano%'
   OR product_name ILIKE '%lato%'
   OR product_name ILIKE '%rwenzori%'
   OR product_name ILIKE '%nile%'
ORDER BY unit_price DESC;

-- 5. Orders with a discount applied
SELECT order_id, customer_id, total_amount, discount_amount,
       ROUND((discount_amount / total_amount * 100), 1) AS discount_pct
FROM orders
WHERE discount_amount > 0
ORDER BY discount_pct DESC;
```

---

## Common Mistakes

```sql
-- ❌ Using = with NULL
WHERE email = NULL        -- Returns nothing!
-- ✅ Use IS NULL
WHERE email IS NULL

-- ❌ LIKE without a wildcard (same as =)
WHERE name LIKE 'Amina'   -- Only finds exact 'Amina'
-- ✅ Use % for "contains"
WHERE name LIKE '%Amina%'

-- ❌ Forgetting parentheses with OR + AND
WHERE country = 'Uganda' OR country = 'Kenya' AND loyalty_points > 1000
-- ✅ Clear parentheses
WHERE (country = 'Uganda' OR country = 'Kenya') AND loyalty_points > 1000

-- ❌ Using BETWEEN for exclusive ranges
WHERE order_date BETWEEN '2024-11-01' AND '2024-11-30'
-- Misses orders at 2024-11-30 14:30:00!
-- ✅ Use < for the end date
WHERE order_date >= '2024-11-01' AND order_date < '2024-12-01'
```

---

## Practice Exercises

1. Find all products where the name contains "Flour" OR "Rice"
2. Find all orders placed between 1 August and 31 October 2024
3. Find customers whose loyalty_points are NOT between 1000 and 3000
4. Find the top 3 most expensive products in category 4 (Cooking Essentials)
5. Find all products from Unilever East Africa that are not in the Household category
6. Show all customers sorted by country A-Z, then by loyalty_points highest first

*Solutions: [solutions/chapter-03-solutions.sql](../solutions/chapter-03-solutions.sql)*

---

## Summary

| Clause | Purpose | Example |
|---|---|---|
| `WHERE col = val` | Exact match | `WHERE country = 'Uganda'` |
| `BETWEEN a AND b` | Inclusive range | `WHERE price BETWEEN 100 AND 500` |
| `IN (list)` | Match any in list | `WHERE country IN ('Uganda','Kenya')` |
| `LIKE 'pattern%'` | Pattern match | `WHERE name LIKE 'A%'` |
| `IS NULL` | Check for missing | `WHERE email IS NULL` |
| `AND` | Both conditions | `WHERE x AND y` |
| `OR` | Either condition | `WHERE x OR y` |
| `NOT` | Negate | `WHERE NOT x` |
| `ORDER BY col DESC` | Sort | `ORDER BY price DESC` |
| `LIMIT n OFFSET m` | Paginate | `LIMIT 10 OFFSET 20` |

---

## 👉 Next: [Chapter 04 — Aggregation & Grouping](../04-aggregation-grouping/README.md)
