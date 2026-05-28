# Chapter 17 — Transactions and ACID

> *"A bank transfer that moves money out of one account but fails before it moves it into the other account is a disaster. Transactions exist to prevent exactly this."*

---

## What You Will Learn
- What a transaction is
- ACID properties — Atomicity, Consistency, Isolation, Durability
- BEGIN, COMMIT, ROLLBACK
- SAVEPOINT — partial rollbacks
- Isolation levels and what they protect against
- Deadlocks and how to avoid them
- Practical transaction patterns

---

## What Is a Transaction?

A transaction is a group of SQL statements that must all succeed together, or all fail together. There is no in-between.

```sql
-- Without a transaction, if step 2 fails, step 1 already happened:
UPDATE accounts SET balance = balance - 500000 WHERE account_id = 1;  -- done
UPDATE accounts SET balance = balance + 500000 WHERE account_id = 2;  -- crashes!
-- Account 1 lost 500,000. Account 2 never received it. Money vanished.

-- With a transaction:
BEGIN;
UPDATE accounts SET balance = balance - 500000 WHERE account_id = 1;
UPDATE accounts SET balance = balance + 500000 WHERE account_id = 2;
COMMIT;   -- both changes happen together, or neither does
```

---

## ACID Properties

Every transaction must satisfy four guarantees:

**Atomicity** — All or nothing. Either all statements in the transaction succeed, or none of them do.

**Consistency** — A transaction takes the database from one valid state to another. Constraints, foreign keys, and rules are enforced at COMMIT.

**Isolation** — A transaction cannot see the in-progress changes of other transactions. Other transactions see either the before or after state.

**Durability** — Once COMMIT is confirmed, the data is permanently saved, even if the server crashes a second later.

---

## BEGIN, COMMIT, ROLLBACK

```sql
-- Start a transaction
BEGIN;

-- Make changes
INSERT INTO orders (customer_id, total_amount, order_date)
VALUES (1, 85000, CURRENT_DATE);

-- Something goes wrong — undo everything since BEGIN
ROLLBACK;

-- Now try again
BEGIN;

INSERT INTO orders (customer_id, total_amount, order_date)
VALUES (1, 85000, CURRENT_DATE)
RETURNING order_id;   -- returns the new order_id

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (101, 5, 2, 42500);

-- Everything looks good — commit
COMMIT;
```

---

## SAVEPOINT — Partial Rollbacks

SAVEPOINTs let you rollback to a specific point within a transaction without undoing everything.

```sql
BEGIN;

INSERT INTO customers (first_name, last_name, email)
VALUES ('Amina', 'Nalwanga', 'amina@email.com');

SAVEPOINT after_customer;   -- save this point

INSERT INTO orders (customer_id, total_amount)
VALUES (LASTVAL(), 50000);

-- Oh wait, something wrong with the order — roll back to the savepoint
ROLLBACK TO SAVEPOINT after_customer;
-- The customer insert is still in the transaction, but the order is undone

-- Fix the order and try again
INSERT INTO orders (customer_id, total_amount)
VALUES (LASTVAL(), 55000);

COMMIT;   -- commit the customer + corrected order
```

---

## Isolation Levels

Isolation levels control what a transaction can see from other concurrent transactions.

### The Problems Isolation Protects Against

**Dirty Read** — Reading changes from another transaction that hasn't committed yet. If that transaction rolls back, you read data that never existed.

**Non-Repeatable Read** — You read a row, another transaction modifies it, you read it again and get different data.

**Phantom Read** — You run a query, another transaction inserts rows, you run the same query and get more rows.

### Isolation Levels

```sql
-- Set the isolation level for this transaction
BEGIN ISOLATION LEVEL READ COMMITTED;      -- default in PostgreSQL
BEGIN ISOLATION LEVEL REPEATABLE READ;
BEGIN ISOLATION LEVEL SERIALIZABLE;

-- Or set for the session:
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
```

| Level | Dirty Read | Non-Repeatable Read | Phantom Read |
|---|---|---|---|
| READ UNCOMMITTED | Possible | Possible | Possible |
| READ COMMITTED | Prevented | Possible | Possible |
| REPEATABLE READ | Prevented | Prevented | Possible |
| SERIALIZABLE | Prevented | Prevented | Prevented |

**READ COMMITTED** (default): Each query in a transaction sees only committed data at the moment the query starts. Good for most operations.

**REPEATABLE READ**: All queries in a transaction see the same snapshot of the database as of when the transaction started. Good for reporting.

**SERIALIZABLE**: Transactions behave as if they ran one at a time in sequence. Safest, but slowest. Use for financial calculations that cannot tolerate any concurrent interference.

---

## Practical Transaction Patterns

### Bank Transfer

```sql
BEGIN;

-- Check balance before deducting
SELECT balance FROM accounts WHERE account_id = 1 FOR UPDATE;  -- lock the row
-- FOR UPDATE prevents another transaction from modifying this row until we commit

UPDATE accounts SET balance = balance - 500000 WHERE account_id = 1;
UPDATE accounts SET balance = balance + 500000 WHERE account_id = 2;

-- Verify: ensure balance didn't go negative
DO $$
BEGIN
    IF (SELECT balance FROM accounts WHERE account_id = 1) < 0 THEN
        RAISE EXCEPTION 'Insufficient funds';
    END IF;
END $$;

COMMIT;
```

### Order Placement with Inventory Check

```sql
BEGIN;

-- Lock the product row to prevent overselling
SELECT stock_quantity FROM products WHERE product_id = 5 FOR UPDATE;

-- Check stock
DO $$
BEGIN
    IF (SELECT stock_quantity FROM products WHERE product_id = 5) < 3 THEN
        RAISE EXCEPTION 'Insufficient stock';
    END IF;
END $$;

-- Place the order
INSERT INTO orders (customer_id, total_amount) VALUES (1, 25000) RETURNING order_id;
INSERT INTO order_items (order_id, product_id, quantity) VALUES (LASTVAL(), 5, 3);

-- Deduct stock
UPDATE products SET stock_quantity = stock_quantity - 3 WHERE product_id = 5;

COMMIT;
```

---

## Deadlocks

A deadlock happens when two transactions are each waiting for the other to release a lock.

```
Transaction A:             Transaction B:
LOCK table customers       LOCK table orders
... (waiting for orders)   ... (waiting for customers)
```

Both are stuck forever. PostgreSQL detects this and kills one of them.

**How to avoid deadlocks:**
1. Always lock tables in the same order
2. Keep transactions short
3. Use `SELECT ... FOR UPDATE NOWAIT` to fail immediately instead of waiting

```sql
-- NOWAIT: fail immediately if the row is already locked by another transaction
SELECT * FROM accounts WHERE account_id = 1 FOR UPDATE NOWAIT;
-- If locked, raises: ERROR: could not obtain lock on row in relation "accounts"

-- SKIP LOCKED: skip locked rows instead of waiting
SELECT * FROM job_queue WHERE status = 'pending' FOR UPDATE SKIP LOCKED LIMIT 1;
-- Useful for queue processing — multiple workers grab different rows
```

---

## Autocommit

By default, in most SQL clients, each statement is its own transaction (autocommit mode). This means:

```sql
-- In autocommit mode, each statement commits immediately:
UPDATE accounts SET balance = 0;   -- ← immediately committed, no undo!

-- To use explicit transactions, always start with BEGIN
BEGIN;
UPDATE accounts SET balance = 0;
ROLLBACK;   -- whew, undone
```

In application code, databases libraries typically autocommit by default. Always be aware of when you're in a transaction and when you're not.

---

## Practice Exercises

1. Write a transaction that transfers 100,000 UGX from account 5 to account 8. Include a check that rolls back if the sending account has insufficient funds.
2. What isolation level would you choose for a daily sales report that reads the same data multiple times during generation? Why?
3. Write a transaction that places an order: insert the order, insert all order items, and decrement stock. Rollback if stock would go below 0.
4. Explain what would go wrong if you ran these two statements without a transaction:
   ```sql
   DELETE FROM order_items WHERE order_id = 500;
   DELETE FROM orders WHERE order_id = 500;
   ```
   (Hint: what if the server crashes between the two statements?)

---

## Next: [Chapter 18 — Stored Procedures and Functions](../18-stored-procedures-functions/README.md)
