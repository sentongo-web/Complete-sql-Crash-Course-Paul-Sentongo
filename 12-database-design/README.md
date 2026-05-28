# Chapter 12 — Database Design

> *"A good database design is invisible — the app just works. A bad design becomes a disaster that every developer after you has to work around."*

---

## What You Will Learn
- How to think about database design
- Identifying entities and relationships
- Choosing primary keys
- One-to-many, many-to-many, one-to-one relationships
- Drawing ER diagrams
- Design decisions and their tradeoffs
- A full worked example

---

## The Design Process

Good database design follows a simple process:

1. Understand the domain — what things exist? what happens?
2. Identify entities — things that need their own table
3. Identify attributes — what do we know about each thing?
4. Identify relationships — how are things connected?
5. Choose keys — how do we uniquely identify each thing?
6. Draw the ER diagram
7. Write the CREATE TABLE statements
8. Test with sample data

---

## Step 1: Understanding the Domain

The design always starts with understanding the real world. Let's design a database for a school.

Questions to ask:
- What are the main things in this system? (students, teachers, courses, grades)
- What do we need to know about each thing?
- How are they related? (a student can enroll in many courses; a course has many students)
- What events happen? (enrollment, grading, attendance)
- What reports does the school need?

---

## Step 2: Identifying Entities

An entity is a thing you need to track. Entities become tables.

From the school domain:
- **Student** — a person enrolled in the school
- **Teacher** — a person who teaches
- **Course** — a subject being offered
- **Room** — a physical classroom
- **Enrollment** — the fact that a student is taking a course
- **Grade** — a student's score in a course

---

## Step 3: Identifying Relationships

| Relationship | Type | Example |
|---|---|---|
| Student — Enrollment | One-to-many | One student has many enrollments |
| Course — Enrollment | One-to-many | One course has many students enrolled |
| Teacher — Course | One-to-many | One teacher teaches many courses |
| Room — Course | One-to-many | One room hosts many courses |

The Enrollment table is a **junction table** — it handles the many-to-many relationship between students and courses.

---

## Step 4: ER Diagram

```
STUDENTS                   ENROLLMENTS              COURSES
student_id (PK)  ─────── student_id (FK)     ──── course_id (PK)
first_name               course_id (FK)            course_name
last_name                enrolled_date             teacher_id (FK)
email                    grade                     room_id (FK)
date_of_birth            status                    credits
city                                               semester

TEACHERS                                     ROOMS
teacher_id (PK)                              room_id (PK)
first_name                                   room_name
last_name                                    capacity
email                                        building
department
```

---

## Step 5: CREATE TABLE Statements

```sql
CREATE TABLE rooms (
    room_id     SERIAL PRIMARY KEY,
    room_name   VARCHAR(20) UNIQUE NOT NULL,   -- e.g. 'LT-01', 'LAB-3'
    capacity    INTEGER NOT NULL,
    building    VARCHAR(100)
);

CREATE TABLE teachers (
    teacher_id  SERIAL PRIMARY KEY,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(200) UNIQUE NOT NULL,
    department  VARCHAR(100),
    hired_at    DATE DEFAULT CURRENT_DATE
);

CREATE TABLE courses (
    course_id   SERIAL PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,   -- e.g. 'CS101'
    course_name VARCHAR(200) NOT NULL,
    teacher_id  INTEGER REFERENCES teachers(teacher_id),
    room_id     INTEGER REFERENCES rooms(room_id),
    credits     INTEGER DEFAULT 3,
    semester    VARCHAR(20) NOT NULL,          -- e.g. '2024-S1'
    max_students INTEGER DEFAULT 40
);

CREATE TABLE students (
    student_id  SERIAL PRIMARY KEY,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(200) UNIQUE NOT NULL,
    date_of_birth DATE,
    city        VARCHAR(100),
    enrolled_at DATE DEFAULT CURRENT_DATE,
    status      VARCHAR(20) DEFAULT 'active'   -- 'active', 'graduated', 'suspended'
);

CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id  INTEGER REFERENCES students(student_id),
    course_id   INTEGER REFERENCES courses(course_id),
    enrolled_at DATE DEFAULT CURRENT_DATE,
    grade       DECIMAL(5,2),
    status      VARCHAR(20) DEFAULT 'enrolled', -- 'enrolled', 'completed', 'dropped'
    UNIQUE (student_id, course_id)             -- a student can't enroll twice in same course
);
```

---

## Relationship Types in SQL

### One-to-Many

One customer can have many orders. One teacher can teach many courses.

```sql
-- The "many" side holds the foreign key
CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),  -- FK on the "many" side
    order_date  DATE
);
```

### Many-to-Many

Students and courses. Products and orders. Actors and movies.

```sql
-- Requires a junction table
CREATE TABLE student_courses (
    student_id  INTEGER REFERENCES students(student_id),
    course_id   INTEGER REFERENCES courses(course_id),
    PRIMARY KEY (student_id, course_id)  -- composite primary key
);
```

### One-to-One

Each person has one passport. Each employee has one computer.

```sql
-- Put the FK on whichever side makes more sense
CREATE TABLE employee_computers (
    assignment_id SERIAL PRIMARY KEY,
    employee_id   INTEGER UNIQUE REFERENCES employees(employee_id),  -- UNIQUE enforces one-to-one
    computer_id   INTEGER UNIQUE REFERENCES computers(computer_id),
    assigned_at   DATE
);
```

---

## Design Decisions and Tradeoffs

### Should a column be nullable?

Ask: Can this value ever be unknown at the time of insert? If no — add NOT NULL.

```sql
-- A customer must have a name when they register
first_name VARCHAR(100) NOT NULL    -- correct

-- A customer might not provide a phone number
phone VARCHAR(20)                   -- NULL allowed is fine here
```

### What should be a separate table vs a column?

If a value is **repeated across many rows** — make it a table.

```sql
-- BAD: category stored as text — repeated, inconsistent, hard to update
CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(200),
    category      TEXT             -- 'Beverages', 'beverage', 'Beverages '...
);

-- GOOD: category is its own table with a consistent ID
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(200),
    category_id   INTEGER REFERENCES categories(category_id)
);
```

### Composite vs surrogate primary keys

A surrogate key (SERIAL / auto-increment) is usually better than using natural data as the key.

```sql
-- Natural key: using the real-world identifier
CREATE TABLE countries (
    country_code CHAR(2) PRIMARY KEY,   -- 'UG', 'KE', 'GH'
    country_name VARCHAR(100) NOT NULL
);
-- OK here because country codes are stable and truly unique

-- Surrogate key: manufactured integer ID
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,        -- generated, never changes
    order_reference VARCHAR(20) UNIQUE  -- the human-readable reference
);
-- Preferred for most tables because natural data can change
```

---

## Full Worked Example: E-commerce Schema

```sql
CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(200) UNIQUE NOT NULL,
    phone         VARCHAR(20),
    country       VARCHAR(100),
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL,
    parent_id     INTEGER REFERENCES categories(category_id)   -- allows sub-categories
);

CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    sku           VARCHAR(50) UNIQUE NOT NULL,
    product_name  VARCHAR(200) NOT NULL,
    description   TEXT,
    category_id   INTEGER REFERENCES categories(category_id),
    unit_price    DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    cost_price    DECIMAL(10,2),
    stock_qty     INTEGER DEFAULT 0 CHECK (stock_qty >= 0),
    is_active     BOOLEAN DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT NOW()
);

CREATE TABLE orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INTEGER REFERENCES customers(customer_id),
    status        VARCHAR(30) DEFAULT 'pending',   -- 'pending', 'paid', 'shipped', 'delivered'
    total_amount  DECIMAL(12,2),
    shipping_addr TEXT,
    placed_at     TIMESTAMP DEFAULT NOW(),
    shipped_at    TIMESTAMP,
    delivered_at  TIMESTAMP
);

CREATE TABLE order_items (
    item_id       SERIAL PRIMARY KEY,
    order_id      INTEGER REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id    INTEGER REFERENCES products(product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(10,2) NOT NULL,   -- price at time of purchase (not current)
    subtotal      DECIMAL(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);
```

---

## Practice Exercises

1. Design a database for a hospital. It needs to track: patients, doctors, appointments, and prescriptions. Write the CREATE TABLE statements.
2. A library needs to track: books, members, and loans (who borrowed which book and when). Design the schema. Consider that a book can have multiple copies.
3. For the e-commerce schema above, add a `reviews` table where customers can review products they have purchased. Include a rating (1-5) and a text review.
4. What is wrong with this design? Fix it:
   ```sql
   CREATE TABLE orders (
       order_id INTEGER,
       customer_name TEXT,
       customer_email TEXT,
       product1_name TEXT,
       product1_qty INTEGER,
       product2_name TEXT,
       product2_qty INTEGER
   );
   ```
5. Design a many-to-many relationship between `employees` and `projects` where an employee can work on many projects, and a project can have many employees, each with a role (e.g. 'lead', 'developer', 'reviewer').

---

## Next: [Chapter 13 — Normalization](../13-normalization/README.md)
