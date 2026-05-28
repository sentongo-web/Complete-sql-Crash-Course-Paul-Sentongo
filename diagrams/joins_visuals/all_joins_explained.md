# SQL JOINs — Visual Guide

> *"A JOIN is like matching two lists using a common field. If both lists have a customer ID, you can combine information from both using that ID."*

---

## The Setup: Two Tables

We'll use two simple tables throughout these examples.

**Customers Table** (5 rows)
```
customer_id | name
------------|--------
1           | Amina
2           | John
3           | Grace
4           | Samuel
5           | Fatima      ← No orders (5 is not in orders table)
```

**Orders Table** (5 rows)
```
order_id | customer_id | amount
---------|-------------|--------
101      | 1           | 45,000
102      | 2           | 22,000
103      | 1           | 67,000    ← Amina ordered twice
104      | 3           | 78,000
105      | 6           | 15,000    ← customer_id=6 doesn't exist!
```

Note the interesting cases:
- Fatima (customer_id=5) has NO orders
- Order 105 has customer_id=6 which doesn't exist in customers

---

## INNER JOIN — Only Matching Rows

**Plain English:** "Give me only the rows that have a match in BOTH tables."

```
Customers          ∩          Orders
   Table                       Table
┌─────────┐       ╔═══╗       ┌─────────┐
│ Amina   │───────║ ✓ ║───────│ Order 101│
│ John    │───────║ ✓ ║───────│ Order 102│
│ Grace   │───────║ ✓ ║───────│ Order 104│
│ Samuel  │       ║   ║       │          │ ← Samuel: no match
│ Fatima  │       ║   ║       │          │ ← Fatima: no match
└─────────┘       ╚═══╝       └─────────┘
                                │ Order 105│ ← No match in customers
```

```sql
SELECT
    c.name,
    o.order_id,
    o.amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;
```

**Result:**
```
name  | order_id | amount
------|----------|--------
Amina | 101      | 45,000
John  | 102      | 22,000
Amina | 103      | 67,000    ← Amina appears twice (two orders)
Grace | 104      | 78,000
```

Samuel and Fatima are **excluded** (no orders).
Order 105 is **excluded** (customer doesn't exist).

---

## LEFT JOIN — All Left + Matching Right

**Plain English:** "Give me EVERY row from the left (first) table. If there's a match in the right table, include it. If not, put NULL."

```
Customers          LEFT JOIN          Orders
   Table           (all left)          Table
┌─────────┐                          ┌─────────┐
│ Amina   │ ─────────────────────────│ Order 101│
│ John    │ ─────────────────────────│ Order 102│
│ Grace   │ ─────────────────────────│ Order 104│
│ Samuel  │ ─────── NULL ────────────│ (nothing)│ ← Samuel included with NULL
│ Fatima  │ ─────── NULL ────────────│ (nothing)│ ← Fatima included with NULL
└─────────┘                          └─────────┘
```

```sql
SELECT
    c.name,
    o.order_id,
    o.amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;
```

**Result:**
```
name   | order_id | amount
-------|----------|--------
Amina  | 101      | 45,000
John   | 102      | 22,000
Amina  | 103      | 67,000
Grace  | 104      | 78,000
Samuel | NULL     | NULL    ← Samuel has no orders (NULL)
Fatima | NULL     | NULL    ← Fatima has no orders (NULL)
```

**When to use LEFT JOIN:**
- Find all customers, including those who haven't ordered yet
- Find all products, including those that have never been sold
- Find all employees, including those who haven't processed an order

---

## RIGHT JOIN — All Right + Matching Left

**Plain English:** "Give me EVERY row from the right (second) table. If there's a match in the left table, include it. If not, put NULL."

```sql
SELECT
    c.name,
    o.order_id,
    o.amount
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;
```

**Result:**
```
name  | order_id | amount
------|----------|--------
Amina | 101      | 45,000
John  | 102      | 22,000
Amina | 103      | 67,000
Grace | 104      | 78,000
NULL  | 105      | 15,000  ← Order 105 has no matching customer!
```

**Tip:** RIGHT JOIN is less common. Most developers prefer to rearrange tables and use LEFT JOIN instead (they're equivalent).

---

## FULL OUTER JOIN — Everything from Both

**Plain English:** "Give me EVERY row from BOTH tables, matching where possible. Use NULL where there is no match."

```sql
SELECT
    c.name,
    o.order_id,
    o.amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;
```

**Result:**
```
name   | order_id | amount
-------|----------|--------
Amina  | 101      | 45,000
John   | 102      | 22,000
Amina  | 103      | 67,000
Grace  | 104      | 78,000
NULL   | 105      | 15,000  ← Order with no customer
Samuel | NULL     | NULL    ← Customer with no order
Fatima | NULL     | NULL    ← Customer with no order
```

---

## CROSS JOIN — Every Combination

**Plain English:** "Match every row in the left table with every row in the right table, regardless of any condition."

```sql
-- If customers has 5 rows and orders has 5 rows...
-- CROSS JOIN produces 5 × 5 = 25 rows!
SELECT c.name, o.order_id
FROM customers c
CROSS JOIN orders o;
```

**When to use CROSS JOIN:**
- Generating all possible combinations (e.g., all size × color combinations for a product)
- Creating test data
- Rarely needed in everyday SQL

---

## SELF JOIN — A Table Joining Itself

**Plain English:** "Join a table with a copy of itself."

**Use case:** An `employees` table where each employee has a `manager_id` that references another employee.

```sql
CREATE TABLE employees (
    employee_id INTEGER,
    name        TEXT,
    manager_id  INTEGER  -- references another employee_id
);
```

```
employee_id | name      | manager_id
------------|-----------|------------
1           | Daniel    | NULL         ← Daniel is the top boss
2           | Sandra    | 1            ← Sandra's manager is Daniel
3           | Peter     | 1            ← Peter's manager is Daniel
4           | Lydia     | 2            ← Lydia's manager is Sandra
```

```sql
-- Who is each employee's manager?
SELECT
    e.name        AS employee_name,
    m.name        AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id;
```

**Result:**
```
employee_name | manager_name
--------------|-------------
Daniel        | NULL          ← No manager (is the boss)
Sandra        | Daniel
Peter         | Daniel
Lydia         | Sandra
```

---

## Summary: When to Use Each JOIN

| JOIN Type | Use When... | Keeps nulls from... |
|---|---|---|
| INNER JOIN | You only want matched rows | Neither table |
| LEFT JOIN | You want all rows from the left table | Right table |
| RIGHT JOIN | You want all rows from the right table | Left table |
| FULL OUTER JOIN | You want all rows from both tables | Both tables |
| CROSS JOIN | You want all possible combinations | N/A |
| SELF JOIN | A table has a reference to itself | Depends on type |

---

## Visual Memory Aid

```
INNER JOIN:    [  A ∩ B  ]           Only the overlap
LEFT JOIN:     [A [A ∩ B]]           All of A + matches from B
RIGHT JOIN:    [[A ∩ B] B]           All of B + matches from A
FULL JOIN:     [A [A ∩ B] B]         Everything from both
CROSS JOIN:    A × B                 All combinations
```

---

*Next: See Chapter 05 for hands-on JOIN exercises with the retail store dataset.*
