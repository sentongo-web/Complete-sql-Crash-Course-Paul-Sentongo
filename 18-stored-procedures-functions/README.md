# Chapter 18 — Stored Procedures and Functions

> *"A function is a saved query with a name. You write it once, call it anywhere. It also runs inside the database, which means it's fast."*

---

## What You Will Learn
- The difference between functions and procedures
- Creating SQL functions
- PL/pgSQL — the procedural language for PostgreSQL
- Triggers — automatic actions when data changes
- Common use cases for each

---

## Functions vs Stored Procedures

| | Function | Stored Procedure |
|---|---|---|
| Returns value | Yes (required) | Optional |
| Can use in SELECT | Yes | No |
| Transaction control | No (can't COMMIT/ROLLBACK) | Yes (can COMMIT/ROLLBACK) |
| Use for | Calculations, transformations | Multi-step operations, ETL |

---

## SQL Functions — Simple Reusable Calculations

```sql
-- Function: calculate the total for an order
CREATE OR REPLACE FUNCTION get_order_total(p_order_id INTEGER)
RETURNS DECIMAL(12,2)
LANGUAGE SQL
AS $$
    SELECT COALESCE(SUM(subtotal), 0)
    FROM order_items
    WHERE order_id = p_order_id;
$$;

-- Use the function in a query
SELECT order_id, get_order_total(order_id) AS total
FROM orders
LIMIT 5;

-- Function: get the customer's full name
CREATE OR REPLACE FUNCTION full_name(first_name TEXT, last_name TEXT)
RETURNS TEXT
LANGUAGE SQL IMMUTABLE
AS $$
    SELECT first_name || ' ' || last_name;
$$;

-- Use it
SELECT full_name(first_name, last_name) AS name, email
FROM customers;
```

---

## PL/pgSQL Functions — Logic and Control Flow

PL/pgSQL lets you write functions with variables, IF/ELSE, loops, and exception handling.

```sql
-- Function: determine customer loyalty tier
CREATE OR REPLACE FUNCTION loyalty_tier(points INTEGER)
RETURNS TEXT
LANGUAGE plpgsql IMMUTABLE
AS $$
BEGIN
    IF points >= 5000 THEN
        RETURN 'Platinum';
    ELSIF points >= 3000 THEN
        RETURN 'Gold';
    ELSIF points >= 1000 THEN
        RETURN 'Silver';
    ELSE
        RETURN 'Bronze';
    END IF;
END;
$$;

-- Use it
SELECT first_name, loyalty_points, loyalty_tier(loyalty_points) AS tier
FROM customers
ORDER BY loyalty_points DESC;
```

```sql
-- Function: calculate age from date of birth
CREATE OR REPLACE FUNCTION age_years(birth_date DATE)
RETURNS INTEGER
LANGUAGE plpgsql IMMUTABLE
AS $$
BEGIN
    RETURN EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date))::INTEGER;
END;
$$;

SELECT first_name, date_of_birth, age_years(date_of_birth) AS age
FROM customers
WHERE date_of_birth IS NOT NULL
ORDER BY age DESC;
```

---

## Functions That Return Tables

```sql
-- Return a table of top-spending customers for a given year
CREATE OR REPLACE FUNCTION top_customers(p_year INTEGER, p_limit INTEGER DEFAULT 10)
RETURNS TABLE (
    customer_id   INTEGER,
    customer_name TEXT,
    total_spent   DECIMAL(12,2),
    order_count   INTEGER
)
LANGUAGE SQL
AS $$
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name,
        SUM(o.total_amount)::DECIMAL(12,2),
        COUNT(o.order_id)::INTEGER
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE EXTRACT(YEAR FROM o.order_date) = p_year
    GROUP BY c.customer_id, c.first_name, c.last_name
    ORDER BY SUM(o.total_amount) DESC
    LIMIT p_limit;
$$;

-- Use it like a table
SELECT * FROM top_customers(2024);
SELECT * FROM top_customers(2024, 5);   -- top 5 only
```

---

## Stored Procedures

Procedures are for multi-step operations that need transaction control.

```sql
-- Procedure: complete an order (update status, deduct stock, record payment)
CREATE OR REPLACE PROCEDURE complete_order(p_order_id INTEGER, p_payment_method TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_customer_id INTEGER;
    v_item RECORD;
BEGIN
    -- Get order info
    SELECT customer_id INTO v_customer_id
    FROM orders WHERE order_id = p_order_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Order % not found', p_order_id;
    END IF;

    -- Update order status
    UPDATE orders
    SET status = 'completed', payment_method = p_payment_method
    WHERE order_id = p_order_id;

    -- Deduct stock for each item
    FOR v_item IN
        SELECT product_id, quantity FROM order_items WHERE order_id = p_order_id
    LOOP
        UPDATE products
        SET stock_quantity = stock_quantity - v_item.quantity
        WHERE product_id = v_item.product_id;

        -- Check for negative stock
        IF (SELECT stock_quantity FROM products WHERE product_id = v_item.product_id) < 0 THEN
            RAISE EXCEPTION 'Insufficient stock for product %', v_item.product_id;
        END IF;
    END LOOP;

    -- Add loyalty points to customer
    UPDATE customers
    SET loyalty_points = loyalty_points + (
        SELECT (total_amount / 1000)::INTEGER FROM orders WHERE order_id = p_order_id
    )
    WHERE customer_id = v_customer_id;

    COMMIT;
END;
$$;

-- Call the procedure
CALL complete_order(101, 'mobile_money');
```

---

## Triggers — Automatic Actions on Data Changes

A trigger runs a function automatically when data changes in a table.

```sql
-- Step 1: Create the trigger function
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();   -- set updated_at to current time on every update
    RETURN NEW;               -- return the modified row
END;
$$;

-- Step 2: Attach it to a table
CREATE TRIGGER set_updated_at
BEFORE UPDATE ON posts
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();

-- Now every UPDATE on posts automatically sets updated_at:
UPDATE posts SET title = 'New Title' WHERE post_id = 1;
-- updated_at is automatically set to NOW() — you don't have to do it manually
```

```sql
-- Trigger: maintain a running balance on accounts
CREATE OR REPLACE FUNCTION record_balance_after_transaction()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Update the account balance
    IF NEW.transaction_type = 'deposit' THEN
        UPDATE accounts SET balance = balance + NEW.amount WHERE account_id = NEW.account_id;
    ELSIF NEW.transaction_type = 'withdrawal' THEN
        UPDATE accounts SET balance = balance - NEW.amount WHERE account_id = NEW.account_id;
    END IF;

    -- Record the balance after this transaction
    NEW.balance_after = (SELECT balance FROM accounts WHERE account_id = NEW.account_id);
    RETURN NEW;
END;
$$;

CREATE TRIGGER after_transaction_insert
BEFORE INSERT ON transactions
FOR EACH ROW
EXECUTE FUNCTION record_balance_after_transaction();
```

---

## Dropping Functions and Triggers

```sql
-- Drop a function
DROP FUNCTION IF EXISTS loyalty_tier(INTEGER);
DROP FUNCTION IF EXISTS top_customers(INTEGER, INTEGER);

-- Drop a trigger
DROP TRIGGER IF EXISTS set_updated_at ON posts;

-- Drop the trigger function
DROP FUNCTION IF EXISTS update_updated_at();
```

---

## When to Use Functions and Procedures

**Use a SQL function when:**
- You have a calculation that appears in multiple queries
- You want to encapsulate a complex expression
- You need a reusable lookup (e.g., age from date_of_birth)

**Use a PL/pgSQL function when:**
- You need IF/ELSE logic
- You need to loop over rows
- You need exception handling

**Use a stored procedure when:**
- You need to run multi-step operations with COMMIT/ROLLBACK control
- You're implementing a business process (completing an order, processing payroll)

**Use a trigger when:**
- You need to automatically maintain derived data (updated_at timestamps)
- You need audit logging (who changed what and when)
- You need to enforce a business rule that's too complex for a constraint

---

## Practice Exercises

1. Write a function `days_since_last_order(p_customer_id INTEGER)` that returns the number of days since a customer's most recent order, or NULL if they have never ordered.
2. Write a function `category_revenue(p_category_id INTEGER, p_year INTEGER)` that returns the total revenue for a product category in a given year.
3. Write a trigger that inserts a row into an `audit_log` table every time a row in the `products` table is updated. The log should record: table name, operation type ('UPDATE'), the product_id, and the timestamp.
4. Write a stored procedure `refund_order(p_order_id INTEGER)` that: changes the order status to 'refunded', restores the stock quantity for each order item, and deducts the loyalty points that were awarded for this order.

---

## Next: [Chapter 19 — Views and Materialized Views](../19-views-materialized-views/README.md)
