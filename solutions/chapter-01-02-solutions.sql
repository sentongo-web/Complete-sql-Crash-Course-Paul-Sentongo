-- ============================================================
-- File: solutions/chapter-01-02-solutions.sql
-- Solutions for Chapters 01 & 02 Exercises
-- Author: Paul Sentongo
-- Note: Try the exercises yourself before reading these!
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- SECTION A — BEGINNER SOLUTIONS
-- ────────────────────────────────────────────────────────────

-- Exercise A1: Your First SELECT
SELECT * FROM customers;


-- Exercise A2: Specific Columns
SELECT first_name, last_name, country
FROM customers;


-- Exercise A3: Count Rows
SELECT COUNT(*) AS total_customers
FROM customers;
-- Expected: 20


-- Exercise A4: Distinct Values
SELECT DISTINCT country
FROM customers
ORDER BY country;
-- Expected: Ghana, Kenya, Nigeria, Rwanda, Senegal, Sierra Leone, Uganda


-- Exercise A5: Sorting A-Z
SELECT *
FROM customers
ORDER BY last_name ASC;


-- Exercise A6: Most Expensive Products
SELECT product_name, unit_price
FROM products
ORDER BY unit_price DESC;


-- Exercise A7: Limit Results
SELECT *
FROM customers
LIMIT 5;


-- Exercise A8: Filter by Country
SELECT *
FROM customers
WHERE country = 'Uganda';
-- Expected: ~8 customers from Uganda


-- Exercise A9: Products Over 10,000
SELECT product_name, unit_price
FROM products
WHERE unit_price > 10000
ORDER BY unit_price DESC;


-- Exercise A10: Missing Email
SELECT customer_id, first_name, last_name
FROM customers
WHERE email IS NULL;
-- In our dataset, all have emails. In the messy dataset version, some won't.


-- ────────────────────────────────────────────────────────────
-- SECTION B — INTERMEDIATE SOLUTIONS
-- ────────────────────────────────────────────────────────────

-- Exercise B1: Uganda + High Loyalty Points
SELECT first_name, last_name, country, loyalty_points
FROM customers
WHERE country = 'Uganda'
  AND loyalty_points > 2000
ORDER BY loyalty_points DESC;
-- Expected: Michael Ssemakula, Agnes Nambi, Amina Nalwanga, Francis Kato


-- Exercise B2: Kenya OR Ghana
SELECT first_name, last_name, country
FROM customers
WHERE country = 'Kenya'
   OR country = 'Ghana'
ORDER BY country, last_name;


-- Exercise B3: BETWEEN 5000 and 20000
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 5000 AND 20000
ORDER BY unit_price;


-- Exercise B4: Products with "Oil" in name
SELECT product_name, unit_price, category_id
FROM products
WHERE product_name LIKE '%Oil%'
   OR product_name LIKE '%oil%';

-- Better version (case-insensitive in PostgreSQL):
SELECT product_name, unit_price
FROM products
WHERE LOWER(product_name) LIKE '%oil%';


-- Exercise B5: IN Operator
SELECT first_name, last_name, country
FROM customers
WHERE country IN ('Uganda', 'Kenya', 'Ghana')
ORDER BY country, last_name;


-- Exercise B6: Full Name with Alias
SELECT
    first_name || ' ' || last_name AS full_name,
    country
FROM customers
ORDER BY last_name;


-- Exercise B7: INSERT (use YOUR details)
INSERT INTO customers (first_name, last_name, email, phone, city, country)
VALUES ('Paul', 'Sentongo', 'paul@example.com', '+256700000001', 'Kampala', 'Uganda');

-- Verify the insert:
SELECT * FROM customers WHERE email = 'paul@example.com';


-- Exercise B8: UPDATE
-- First, find the ID of the record you just inserted:
-- SELECT customer_id FROM customers WHERE email = 'paul@example.com';
-- Then update it:
UPDATE customers
SET loyalty_points = 1000
WHERE email = 'paul@example.com';


-- Exercise B9: DELETE (be careful!)
DELETE FROM customers
WHERE email = 'paul@example.com';
-- NEVER run DELETE without a WHERE clause unless you mean to delete everything!


-- Exercise B10: Create Suppliers Table
CREATE TABLE suppliers (
    supplier_id   SERIAL PRIMARY KEY,
    supplier_name VARCHAR(200) NOT NULL,
    country       VARCHAR(100),
    phone         VARCHAR(20),
    email         VARCHAR(200),
    is_active     BOOLEAN DEFAULT TRUE
);

-- Verify:
SELECT * FROM suppliers;


-- ────────────────────────────────────────────────────────────
-- SECTION C — CHALLENGE SOLUTIONS
-- ────────────────────────────────────────────────────────────

-- Exercise C1: Profit Margin
SELECT
    product_name,
    unit_price,
    cost_price,
    ROUND(((unit_price - cost_price) / unit_price::DECIMAL) * 100, 2) AS profit_margin_pct
FROM products
WHERE cost_price IS NOT NULL
ORDER BY profit_margin_pct DESC;


-- Exercise C2: Total Inventory Value
SELECT
    SUM(stock_quantity * cost_price) AS total_inventory_value_ugx
FROM products
WHERE cost_price IS NOT NULL;


-- Exercise C3: Products Per Category
-- Note: We need the categories table for this
SELECT
    c.category_name,
    COUNT(p.product_id) AS product_count
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_name
ORDER BY product_count DESC;


-- Exercise C4: Low Stock Alert
SELECT
    product_name,
    stock_quantity,
    supplier
FROM products
WHERE stock_quantity < 100
ORDER BY stock_quantity ASC;


-- Exercise C5: Hospital Database Design
-- (This is a design exercise — here is one good solution)

CREATE TABLE patients (
    patient_id     SERIAL PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    date_of_birth  DATE NOT NULL,
    phone          VARCHAR(20),
    email          VARCHAR(200),
    address        TEXT,
    blood_type     CHAR(3),             -- 'A+', 'O-', etc.
    registered_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE doctors (
    doctor_id      SERIAL PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),        -- 'Cardiologist', 'Pediatrician', etc.
    phone          VARCHAR(20),
    email          VARCHAR(200),
    hire_date      DATE,
    is_active      BOOLEAN DEFAULT TRUE
);

CREATE TABLE appointments (
    appointment_id    SERIAL PRIMARY KEY,
    patient_id        INTEGER REFERENCES patients(patient_id),
    doctor_id         INTEGER REFERENCES doctors(doctor_id),
    appointment_date  TIMESTAMP NOT NULL,
    reason            TEXT,
    status            VARCHAR(50) DEFAULT 'scheduled',  -- 'scheduled', 'completed', 'cancelled', 'no_show'
    notes             TEXT,
    created_at        TIMESTAMP DEFAULT NOW()
);


-- ────────────────────────────────────────────────────────────
-- BONUS BUSINESS SCENARIO SOLUTIONS
-- ────────────────────────────────────────────────────────────

-- Question 1: Customers per country
SELECT
    country,
    COUNT(*) AS customer_count
FROM customers
GROUP BY country
ORDER BY customer_count DESC;

-- Expected:
-- Uganda   | 8
-- Kenya    | 5
-- Ghana    | 3
-- ...


-- Question 2: Top 5 most expensive products
SELECT
    product_name,
    unit_price
FROM products
ORDER BY unit_price DESC
LIMIT 5;


-- Question 3: Products per category with average price
SELECT
    cat.category_name,
    COUNT(p.product_id)           AS product_count,
    ROUND(AVG(p.unit_price), 2)   AS avg_price,
    MIN(p.unit_price)             AS min_price,
    MAX(p.unit_price)             AS max_price
FROM categories cat
LEFT JOIN products p ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY avg_price DESC;

-- ────────────────────────────────────────────────────────────
-- END OF SOLUTIONS
-- If you got stuck, that is perfectly normal.
-- Re-read the chapter, try again, and compare your approach.
-- ────────────────────────────────────────────────────────────
