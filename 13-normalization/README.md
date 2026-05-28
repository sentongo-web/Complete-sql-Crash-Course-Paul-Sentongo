# Chapter 13 — Normalization

> *"Normalization is the discipline of removing redundancy from a database. Every piece of information lives in exactly one place."*

---

## What You Will Learn
- What normalization is and why it matters
- First Normal Form (1NF)
- Second Normal Form (2NF)
- Third Normal Form (3NF)
- Boyce-Codd Normal Form (BCNF)
- When to denormalize and why

---

## The Problem: Data Redundancy

Start with a badly designed table:

```
orders_flat (one big table, no normalization)

order_id | customer_name | customer_email      | customer_city | product_name     | category    | qty | price
---------|---------------|---------------------|---------------|------------------|-------------|-----|------
1001     | Amina Nalwanga| amina@email.com      | Kampala       | Maize Flour 2kg  | Groceries   | 3   | 8500
1002     | Amina Nalwanga| amina@email.com      | Kampala       | Cooking Oil 2L   | Groceries   | 1   | 18000
1003     | John Okello   | john@email.com       | Gulu          | Sugar 2kg        | Groceries   | 2   | 9500
1004     | Amina Nalwanga| amina@email.com      | Kampala       | Soap Bar         | Household   | 5   | 2000
```

Problems with this design:
- **Update anomaly:** If Amina moves to Entebbe, you must update 3 rows. Miss one and the data is inconsistent.
- **Insert anomaly:** You can't add a product until someone orders it.
- **Delete anomaly:** If John's order is deleted, you lose his contact info entirely.
- **Waste:** Amina's name, email, and city are stored 3 times.

Normalization fixes all of these.

---

## First Normal Form (1NF)

A table is in 1NF when:
1. Each column contains only one value (no lists or sets in a cell)
2. Each row is unique (there is a primary key)
3. There are no repeating groups (no product1, product2, product3 columns)

**Violation example:**

```sql
-- BAD: multiple values in one cell, repeating groups
CREATE TABLE orders_bad (
    order_id     INTEGER,
    customer     TEXT,
    products     TEXT,        -- 'Flour, Oil, Sugar' — multiple values in one cell!
    product1_qty INTEGER,     -- repeating group
    product2_qty INTEGER,
    product3_qty INTEGER
);
```

**Fixed to 1NF:**

```sql
-- GOOD: one value per cell, unique rows
CREATE TABLE orders (
    order_id   INTEGER,
    customer   TEXT,
    PRIMARY KEY (order_id)
);

CREATE TABLE order_items (
    order_id   INTEGER REFERENCES orders(order_id),
    product    TEXT,
    quantity   INTEGER,
    PRIMARY KEY (order_id, product)   -- composite key makes each row unique
);
```

---

## Second Normal Form (2NF)

A table is in 2NF when:
1. It is in 1NF, AND
2. Every non-key column depends on the **entire** primary key (not just part of it)

2NF only applies when the primary key is composite (more than one column).

**Violation example:**

```sql
-- This table has a composite PK: (order_id, product_id)
-- But product_name depends only on product_id, not on the full PK
-- That's a partial dependency — violates 2NF

order_items_bad
┌──────────┬────────────┬──────────────┬──────────┬──────────┐
│ order_id │ product_id │ product_name │ category │ quantity │
├──────────┼────────────┼──────────────┼──────────┼──────────┤
│ 1001     │ P01        │ Maize Flour  │ Groceries│ 3        │
│ 1002     │ P01        │ Maize Flour  │ Groceries│ 1        │  ← product_name repeated
│ 1003     │ P02        │ Cooking Oil  │ Groceries│ 2        │
└──────────┴────────────┴──────────────┴──────────┴──────────┘
```

**Fixed to 2NF — move product info to its own table:**

```sql
CREATE TABLE products (
    product_id   VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    category     VARCHAR(100)
);

CREATE TABLE order_items (
    order_id    INTEGER,
    product_id  VARCHAR(10) REFERENCES products(product_id),
    quantity    INTEGER,
    PRIMARY KEY (order_id, product_id)
    -- quantity depends on BOTH order_id AND product_id — correct
);
```

---

## Third Normal Form (3NF)

A table is in 3NF when:
1. It is in 2NF, AND
2. No non-key column depends on another non-key column (no transitive dependencies)

**Violation example:**

```sql
-- employees_bad
-- zip_code → city (zip code determines the city — transitive dependency)
-- zip_code is not a key, but city depends on it, not on employee_id

employees_bad
┌─────────────┬────────────┬──────────┬───────────┐
│ employee_id │ first_name │ zip_code │ city      │
├─────────────┼────────────┼──────────┼───────────┤
│ 1           │ Amina      │ 00256    │ Kampala   │
│ 2           │ John       │ 00256    │ Kampala   │  ← city determined by zip, not by employee_id
│ 3           │ Grace      │ 00254    │ Nairobi   │
└─────────────┴────────────┴──────────┴───────────┘
```

**Fixed to 3NF:**

```sql
CREATE TABLE zip_codes (
    zip_code    VARCHAR(10) PRIMARY KEY,
    city        VARCHAR(100),
    country     VARCHAR(100)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(100),
    last_name   VARCHAR(100),
    zip_code    VARCHAR(10) REFERENCES zip_codes(zip_code)
);
```

---

## Boyce-Codd Normal Form (BCNF)

BCNF is a stricter version of 3NF. A table is in BCNF when every determinant (a column that determines another column's value) is a candidate key.

Most tables in 3NF are already in BCNF. BCNF violations are rare in practice and only matter in specific edge cases with overlapping candidate keys.

For most real-world work, aiming for 3NF is enough.

---

## Normalizing the Original Example

Start: one big flat table with everything.

End result after normalization:

```sql
-- customers: one row per customer
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(200) UNIQUE,
    city        VARCHAR(100)
);

-- categories: one row per category
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

-- products: one row per product
CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    category_id  INTEGER REFERENCES categories(category_id),
    unit_price   DECIMAL(10,2)
);

-- orders: one row per order
CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),
    order_date  DATE DEFAULT CURRENT_DATE
);

-- order_items: one row per product per order
CREATE TABLE order_items (
    item_id    SERIAL PRIMARY KEY,
    order_id   INTEGER REFERENCES orders(order_id),
    product_id INTEGER REFERENCES products(product_id),
    quantity   INTEGER NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);
```

Now:
- If Amina moves cities, you update ONE row in `customers`
- If a product changes price, you update ONE row in `products`
- You can add products without needing orders
- Deleting an order never deletes customer info

---

## When to Denormalize

Normalization is correct. But there are times you deliberately break the rules for performance.

**Common reasons to denormalize:**
- The query joins 6 tables and runs 10,000 times per second
- You are building a read-heavy reporting table
- The data is historical (it will never change)

```sql
-- Denormalized reporting table: pre-joined for fast dashboard queries
CREATE TABLE order_summary (
    order_id        INTEGER,
    order_date      DATE,
    customer_name   TEXT,         -- denormalized from customers
    customer_country TEXT,        -- denormalized from customers
    product_name    TEXT,         -- denormalized from products
    category_name   TEXT,         -- denormalized from categories
    quantity        INTEGER,
    unit_price      DECIMAL(10,2),
    subtotal        DECIMAL(12,2)
);
-- This table can be rebuilt nightly from the normalized source
```

**Rule:** Normalize first, denormalize only when you have a measured performance problem.

---

## Summary

| Normal Form | Requirement |
|---|---|
| 1NF | One value per cell, unique rows, no repeating groups |
| 2NF | 1NF + all non-key columns depend on the whole primary key |
| 3NF | 2NF + no non-key column depends on another non-key column |
| BCNF | Stricter 3NF — every determinant is a candidate key |

---

## Practice Exercises

1. The following table violates 1NF. Identify the violation and fix it:
   ```
   student_id | name  | courses
   1          | Amina | 'Math, Science, English'
   ```

2. The following table violates 2NF. The primary key is (student_id, course_id). Identify the violation and fix it:
   ```
   student_id | course_id | student_name | course_name | grade
   ```

3. The following table violates 3NF. Identify the transitive dependency and fix it:
   ```
   employee_id | name | department_id | department_name | salary
   ```

4. Normalize this flat table about books borrowed from a library into 3NF:
   ```
   borrow_id | member_name | member_phone | book_title | book_author | isbn | borrowed_date | due_date
   ```

---

## Next: [Chapter 14 — Indexes and Performance](../14-indexes-performance/README.md)
