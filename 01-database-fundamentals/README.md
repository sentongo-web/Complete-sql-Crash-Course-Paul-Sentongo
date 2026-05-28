# Chapter 01 — Database Fundamentals

> *"Before you can build a house, you need to understand what bricks, walls, and foundations are. Before you can write SQL, you need to understand what databases, tables, and keys are."*

---

## What You Will Learn

- What a database is and how it is organized
- Tables, rows, and columns — the building blocks
- Primary keys and why they matter
- Foreign keys and how tables connect to each other
- Data types — what kinds of data a database can store
- How to create your first database and table
- How to insert your first data
- ER diagrams — the blueprints of a database

---

## Baby-Simple Explanation

### The Library Analogy (Revisited and Deepened)

Let's say you run a **school library** in Kampala. You have thousands of books. You need to organize them so you can find any book quickly.

Here is how you organize your library:

```
THE SCHOOL LIBRARY (= the DATABASE)
│
├── Shelf: Fiction Books (= a TABLE)
│   ├── Book 1: Things Fall Apart, Chinua Achebe, 1958  (= a ROW)
│   ├── Book 2: Weep Not Child, Ngugi wa Thiong'o, 1964 (= a ROW)
│   └── Book 3: Purple Hibiscus, Chimamanda Adichie, 2003 (= a ROW)
│
└── Shelf: Science Books (= another TABLE)
    ├── Book 1: A Brief History of Time, Hawking, 1988   (= a ROW)
    └── Book 2: The Selfish Gene, Dawkins, 1976          (= a ROW)
```

Each book has the same type of information: **title, author, year**. These are the **columns**.

Each specific book is one **row**.

All the books on one shelf form a **table**.

The entire library building is the **database**.

---

## Core Concept 1: Tables

A **table** is the most important structure in a relational database. It stores data in rows and columns — just like a spreadsheet.

Here is a table called `customers`:

```
customers
┌─────────────┬────────────┬───────────┬───────────────────────┬─────────┐
│ customer_id │ first_name │ last_name │ email                 │ country │
├─────────────┼────────────┼───────────┼───────────────────────┼─────────┤
│ 1           │ Amina      │ Nalwanga  │ amina@email.com       │ Uganda  │
│ 2           │ John       │ Okello    │ john.okello@email.com │ Kenya   │
│ 3           │ Grace      │ Mensah    │ grace.m@email.com     │ Ghana   │
│ 4           │ Kwame      │ Asante    │ kwame.a@email.com     │ Ghana   │
│ 5           │ Fatima     │ Diallo    │ fatima.d@email.com    │ Senegal │
└─────────────┴────────────┴───────────┴───────────────────────┴─────────┘
```

- Each **column** represents one type of information (customer_id, first_name, etc.)
- Each **row** represents one specific customer (one person)
- The entire grid is the **table**

A database can contain many tables. For a school system, you might have:
- `students` table
- `teachers` table
- `courses` table
- `enrollments` table
- `grades` table

---

## Core Concept 2: Primary Keys

**The Problem:** Imagine two students named "Grace Mensah" in your school. How do you tell them apart in your database?

**The Solution:** Every table needs a unique identifier for each row. This is called the **Primary Key**.

```
students
┌────────────┬─────────────┬───────────────────────────┐
│ student_id │ name        │ email                     │
├────────────┼─────────────┼───────────────────────────┤
│ 1001       │ Grace Mensah│ grace.mensah.1@school.edu │  ← unique row
│ 1002       │ Grace Mensah│ grace.mensah.2@school.edu │  ← different row!
│ 1003       │ Amina Kato  │ amina.kato@school.edu     │
└────────────┴─────────────┴───────────────────────────┘
```

`student_id` is the Primary Key here. Even though two students have the same name, they have **different IDs** — so the database can tell them apart perfectly.

### Rules for Primary Keys

1. **Must be UNIQUE** — no two rows can have the same primary key
2. **Must NOT be NULL** — every row must have a value
3. **Should NOT change** — once assigned, it should stay the same
4. **Usually a number** — integers work best (1, 2, 3...)

```
Analogy: Your National ID number is your primary key as a citizen.
No two people have the same ID number.
The government can find your exact record even if 100 people share your name.
```

---

## Core Concept 3: Foreign Keys

**The Problem:** You have a `customers` table and an `orders` table. How does an order know which customer placed it?

**The Solution:** A **Foreign Key** is a column in one table that points to the Primary Key in another table.

```
customers table                    orders table
┌─────────────┬──────────┐        ┌──────────┬─────────────┬────────┐
│ customer_id │ name     │        │ order_id │ customer_id │ amount │
├─────────────┼──────────┤        ├──────────┼─────────────┼────────┤
│ 1           │ Amina    │◄───────│ 101      │ 1           │ 45,000 │
│ 2           │ John     │◄───────│ 102      │ 2           │ 12,000 │
│ 3           │ Grace    │        │ 103      │ 1           │ 78,000 │ ← Amina again
└─────────────┴──────────┘        └──────────┴─────────────┴────────┘
                                              ↑
                                    This is the FOREIGN KEY
                                    It references customers.customer_id
```

The `customer_id` in the `orders` table is a **Foreign Key**. It says: *"This order belongs to the customer with this ID."*

```
Analogy: Think of a foreign key like a reference number on a receipt.
The receipt (order) says "Customer: KLA-001".
You look up KLA-001 in the customer list and find Amina.
The receipt connects to Amina through her ID.
```

### Why Foreign Keys Matter

- They **prevent orphaned data** (an order that belongs to no one)
- They **maintain relationships** between tables
- They enable you to **JOIN** tables together (a critical SQL skill)

---

## Core Concept 4: Data Types

Every column in a table must be assigned a **data type** — this tells the database what kind of data to expect and store.

### The Main Data Types

| Type | Stores | Examples | When to Use |
|---|---|---|---|
| `INTEGER` (or `INT`) | Whole numbers | 1, 42, 10000 | IDs, quantities, counts |
| `DECIMAL(p, s)` | Exact decimal numbers | 9,999.99 | Prices, money amounts |
| `FLOAT` / `REAL` | Approximate decimals | 3.14159 | Scientific measurements |
| `TEXT` (or `VARCHAR`) | Text strings | 'Kampala', 'John' | Names, addresses, descriptions |
| `CHAR(n)` | Fixed-length text | 'KE', 'UG' | Country codes, gender codes |
| `BOOLEAN` | True or False | TRUE, FALSE | Is active? Has paid? |
| `DATE` | A calendar date | '2024-11-15' | Birthdates, order dates |
| `TIMESTAMP` | Date and time | '2024-11-15 14:30:00' | Login times, transactions |
| `SERIAL` / `BIGSERIAL` | Auto-incrementing integer | 1, 2, 3... | Primary keys (PostgreSQL) |

### Real Example: A Products Table

```sql
CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,      -- auto-incrementing number
    product_name  VARCHAR(200) NOT NULL,   -- up to 200 characters
    price         DECIMAL(10, 2) NOT NULL, -- up to 10 digits, 2 decimal places
    in_stock      BOOLEAN DEFAULT TRUE,    -- true or false
    created_at    TIMESTAMP DEFAULT NOW()  -- auto-set to current time
);
```

### Common Data Type Mistakes

❌ **Don't store phone numbers as INTEGER** — you'll lose leading zeros and can't store + signs
✅ **Store phone numbers as TEXT**: `'+256701234567'`

❌ **Don't store money as FLOAT** — floating point has rounding errors
✅ **Store money as DECIMAL(10, 2)**: `9999.99`

❌ **Don't store dates as TEXT** — you can't do date math on text
✅ **Store dates as DATE or TIMESTAMP**: `'2024-11-15'`

---

## Core Concept 5: Relationships

Tables in a database are connected to each other through **relationships**. There are three types:

### One-to-Many (Most Common)
One customer can place MANY orders. One teacher can teach MANY students.

```
One CUSTOMER ────────── Many ORDERS
One TEACHER  ────────── Many STUDENTS
One PRODUCT  ────────── Many ORDER_ITEMS
```

### One-to-One (Less Common)
One person has ONE passport. One employee has ONE employee profile.

```
One PERSON ─────────── One PASSPORT
```

### Many-to-Many (Requires a Junction Table)
One student can take MANY courses. One course can have MANY students.

```
STUDENTS ───────┬─────────── COURSES
                │
         (via ENROLLMENTS table)
```

---

## Core Concept 6: ER Diagrams

An **Entity-Relationship Diagram** (ER Diagram) is a visual blueprint of a database. It shows tables, their columns, and how they connect.

Here is an ER diagram for a simple school system:

```mermaid
erDiagram
    STUDENTS {
        int student_id PK
        varchar first_name
        varchar last_name
        date birth_date
        varchar email
    }
    COURSES {
        int course_id PK
        varchar course_name
        int teacher_id FK
        int credits
    }
    TEACHERS {
        int teacher_id PK
        varchar first_name
        varchar last_name
        varchar subject
    }
    ENROLLMENTS {
        int enrollment_id PK
        int student_id FK
        int course_id FK
        date enrolled_date
        decimal grade
    }

    STUDENTS ||--o{ ENROLLMENTS : "enrolls in"
    COURSES ||--o{ ENROLLMENTS : "has"
    TEACHERS ||--o{ COURSES : "teaches"
```

**How to read the diagram:**
- Each box is a **table**
- Each line inside the box is a **column**
- `PK` = Primary Key, `FK` = Foreign Key
- `||--o{` means "one to many"

---

## Creating Your First Database and Table

### In PostgreSQL

```sql
-- Step 1: Create a new database
CREATE DATABASE school_db;

-- Step 2: Connect to it (run this in psql)
-- \c school_db

-- Step 3: Create the students table
CREATE TABLE students (
    student_id   SERIAL PRIMARY KEY,
    first_name   VARCHAR(100) NOT NULL,
    last_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(200) UNIQUE NOT NULL,
    birth_date   DATE,
    city         VARCHAR(100),
    enrolled_at  TIMESTAMP DEFAULT NOW()
);

-- Step 4: Create the courses table
CREATE TABLE courses (
    course_id    SERIAL PRIMARY KEY,
    course_name  VARCHAR(200) NOT NULL,
    credits      INTEGER DEFAULT 3,
    description  TEXT
);

-- Step 5: Create the enrollments table (junction table)
CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INTEGER REFERENCES students(student_id),
    course_id     INTEGER REFERENCES courses(course_id),
    enrolled_date DATE DEFAULT CURRENT_DATE,
    grade         DECIMAL(4, 2),
    UNIQUE(student_id, course_id)  -- a student can only enroll once per course
);
```

### In SQLite

```sql
-- SQLite syntax is slightly different — no SERIAL, use AUTOINCREMENT instead
CREATE TABLE students (
    student_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name   TEXT NOT NULL,
    last_name    TEXT NOT NULL,
    email        TEXT UNIQUE NOT NULL,
    birth_date   TEXT,  -- SQLite stores dates as text
    city         TEXT,
    enrolled_at  TEXT DEFAULT CURRENT_TIMESTAMP
);
```

---

## Inserting Data

```sql
-- Insert students
INSERT INTO students (first_name, last_name, email, birth_date, city)
VALUES
    ('Amina',   'Nalwanga', 'amina@school.ug',  '2005-03-15', 'Kampala'),
    ('John',    'Okello',   'john@school.ug',   '2004-07-22', 'Gulu'),
    ('Grace',   'Mensah',   'grace@school.ug',  '2005-11-08', 'Accra'),
    ('Samuel',  'Osei',     'samuel@school.ug', '2004-01-30', 'Kumasi'),
    ('Fatima',  'Diallo',   'fatima@school.ug', '2006-05-17', 'Dakar');

-- Insert courses
INSERT INTO courses (course_name, credits, description)
VALUES
    ('Introduction to Mathematics',  4, 'Algebra, calculus, and statistics basics'),
    ('Computer Science Fundamentals', 3, 'Programming, algorithms, and data structures'),
    ('English Literature',            2, 'African and world literature'),
    ('Biology',                       3, 'Cell biology, genetics, and ecology');

-- Insert enrollments (who is taking which course)
INSERT INTO enrollments (student_id, course_id, grade)
VALUES
    (1, 1, 87.5),  -- Amina in Mathematics
    (1, 2, 92.0),  -- Amina in Computer Science
    (2, 1, 74.0),  -- John in Mathematics
    (2, 3, 88.5),  -- John in English
    (3, 2, 95.0),  -- Grace in Computer Science
    (4, 4, 81.0),  -- Samuel in Biology
    (5, 1, 78.5);  -- Fatima in Mathematics
```

---

## Querying the Data

```sql
-- See all students
SELECT * FROM students;

-- See all courses
SELECT * FROM courses;

-- See student names and the courses they're taking
SELECT
    s.first_name,
    s.last_name,
    c.course_name,
    e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY s.last_name, c.course_name;
```

Result:
```
first_name | last_name | course_name                    | grade
-----------+-----------+--------------------------------+-------
Fatima     | Diallo    | Introduction to Mathematics    | 78.50
Grace      | Mensah    | Computer Science Fundamentals  | 95.00
John       | Okello    | English Literature             | 88.50
John       | Okello    | Introduction to Mathematics    | 74.00
Amina      | Nalwanga  | Computer Science Fundamentals  | 92.00
Amina      | Nalwanga  | Introduction to Mathematics    | 87.50
Samuel     | Osei      | Biology                        | 81.00
```

---

## Common Mistakes Beginners Make

### Mistake 1: Forgetting Primary Keys
```sql
-- ❌ Bad: No primary key — how will you identify rows uniquely?
CREATE TABLE products (
    name  TEXT,
    price DECIMAL
);

-- ✅ Good: Always add a primary key
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name       TEXT NOT NULL,
    price      DECIMAL(10, 2)
);
```

### Mistake 2: Storing Everything in One Table
```sql
-- ❌ Bad: Mixes customer and order data together — creates duplicates
CREATE TABLE orders (
    order_id        INTEGER,
    customer_name   TEXT,  -- what if the name changes?
    customer_email  TEXT,  -- repeated for every order
    order_date      DATE,
    amount          DECIMAL
);

-- ✅ Good: Separate tables connected by a foreign key
-- customers table: one row per customer
-- orders table: one row per order, referencing customer_id
```

### Mistake 3: Using Wrong Data Types
```sql
-- ❌ Bad: Phone as integer, price as text
CREATE TABLE people (
    phone   INTEGER,    -- loses leading zeros!
    salary  TEXT        -- can't do math on text!
);

-- ✅ Good: Appropriate types
CREATE TABLE people (
    phone   VARCHAR(20),
    salary  DECIMAL(12, 2)
);
```

### Mistake 4: Allowing Nulls Where Values Are Required
```sql
-- ❌ Bad: Email can be empty — then how do you contact the customer?
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    email       TEXT          -- NULL allowed by default
);

-- ✅ Good: Add NOT NULL where a value is always required
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    email       TEXT NOT NULL
);
```

---

## Practice Exercises

### Exercise 1 — Beginner
Create a table called `employees` with these columns:
- employee_id (primary key, auto-increment)
- first_name (text, required)
- last_name (text, required)
- department (text)
- salary (decimal, up to 10 digits, 2 decimal places)
- hire_date (date)
- is_active (boolean, default true)

### Exercise 2 — Beginner
Insert 5 employees into the table you just created. Make sure to include employees from at least 3 different departments.

### Exercise 3 — Beginner
Create a `departments` table with:
- department_id (primary key)
- department_name (text, unique, required)
- manager_name (text)

Then update your `employees` table to add a `department_id` column that references the `departments` table.

### Exercise 4 — Intermediate
Design the tables (CREATE TABLE statements only) for a simple **bank** system with:
- accounts
- customers
- transactions

Think about: What is the primary key for each table? What are the foreign keys? What data types make sense?

---

## Solutions

### Solution 1
```sql
CREATE TABLE employees (
    employee_id  SERIAL PRIMARY KEY,
    first_name   VARCHAR(100) NOT NULL,
    last_name    VARCHAR(100) NOT NULL,
    department   VARCHAR(100),
    salary       DECIMAL(10, 2),
    hire_date    DATE,
    is_active    BOOLEAN DEFAULT TRUE
);
```

### Solution 2
```sql
INSERT INTO employees (first_name, last_name, department, salary, hire_date)
VALUES
    ('Amina',   'Nalwanga', 'Engineering',  5500000.00, '2022-01-15'),
    ('John',    'Okello',   'Marketing',    4200000.00, '2021-06-01'),
    ('Grace',   'Mensah',   'Finance',      6800000.00, '2020-03-20'),
    ('Samuel',  'Osei',     'Engineering',  5100000.00, '2023-02-10'),
    ('Fatima',  'Diallo',   'Marketing',    4500000.00, '2022-09-05');
```

### Solution 4
```sql
CREATE TABLE bank_customers (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    id_number     VARCHAR(50) UNIQUE NOT NULL,
    phone         VARCHAR(20),
    date_of_birth DATE,
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE accounts (
    account_id      SERIAL PRIMARY KEY,
    customer_id     INTEGER REFERENCES bank_customers(customer_id),
    account_number  VARCHAR(20) UNIQUE NOT NULL,
    account_type    VARCHAR(50) NOT NULL,  -- 'savings', 'checking', 'business'
    balance         DECIMAL(15, 2) DEFAULT 0.00,
    opened_at       TIMESTAMP DEFAULT NOW(),
    is_active       BOOLEAN DEFAULT TRUE
);

CREATE TABLE transactions (
    transaction_id   SERIAL PRIMARY KEY,
    account_id       INTEGER REFERENCES accounts(account_id),
    transaction_type VARCHAR(50) NOT NULL,  -- 'deposit', 'withdrawal', 'transfer'
    amount           DECIMAL(15, 2) NOT NULL,
    balance_after    DECIMAL(15, 2),
    description      TEXT,
    created_at       TIMESTAMP DEFAULT NOW()
);
```

---

## Mini Project — Design a Library System

**Scenario:** You are building a database for a community library in Kampala.

The library needs to track:
- Books (title, author, ISBN, genre, year published)
- Members (name, phone, membership number, expiry date)
- Loans (which member borrowed which book, when, due date, return date)

**Your Task:**
1. Design the ER diagram on paper (draw boxes and arrows)
2. Write CREATE TABLE statements for all three tables
3. Insert 5 books, 3 members, and 4 loans
4. Write a SELECT query to show all currently borrowed books with the member's name

*Solution is in the [solutions/](../solutions/chapter-01-solutions.sql) folder.*

---

## Interview Questions

**Q: What is a primary key?**
A: A primary key is a column (or set of columns) that uniquely identifies each row in a table. It must be unique and cannot be NULL.

**Q: What is the difference between a primary key and a foreign key?**
A: A primary key uniquely identifies rows in its own table. A foreign key in one table references the primary key in another table, creating a link between the two tables.

**Q: What is referential integrity?**
A: Referential integrity means that every foreign key value must match an existing primary key value in the referenced table. You cannot have an order referencing a customer_id that doesn't exist.

**Q: When would you use a VARCHAR vs TEXT?**
A: VARCHAR(n) limits the length to n characters and is slightly more efficient when you know the max length. TEXT has no length limit. For most practical purposes, TEXT is fine in PostgreSQL. In MySQL, VARCHAR(n) is preferred.

---

## Summary

| Concept | What It Is | Why It Matters |
|---|---|---|
| Database | Collection of organized tables | Stores all your application data |
| Table | Grid of rows and columns | Each table represents one type of thing |
| Row | One record in a table | One customer, one product, one order |
| Column | One attribute | Customer name, product price, order date |
| Primary Key | Unique row identifier | Tells rows apart uniquely |
| Foreign Key | Link to another table's primary key | Connects related data |
| Data Type | Kind of data stored | INT, TEXT, DATE, DECIMAL, BOOLEAN |
| ER Diagram | Visual blueprint of the database | Helps plan and communicate design |

---

## Next Chapter Preview

In **Chapter 02 — Basic SQL**, you will learn:
- The full syntax of `SELECT` statements
- How to use `INSERT`, `UPDATE`, and `DELETE`
- Writing queries against the retail store dataset
- Selecting specific columns, filtering rows, and updating records

👉 [Continue to Chapter 02 →](../02-basic-sql/README.md)
