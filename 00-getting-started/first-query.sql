-- ============================================================
-- File: 00-getting-started/first-query.sql
-- Chapter: 00 — Getting Started
-- Author: Paul Sentongo
-- Description: Your very first SQL queries. Run these line by
--              line to see SQL in action for the first time.
-- ============================================================


-- ────────────────────────────────────────────────────────────
-- STEP 1: Create a simple table
-- ────────────────────────────────────────────────────────────
-- Think of CREATE TABLE as drawing the structure of a spreadsheet.
-- We are saying: "I want a table called 'students' with
-- three columns: id, name, and city."

CREATE TABLE students (
    id      INTEGER,
    name    TEXT,
    city    TEXT
);


-- ────────────────────────────────────────────────────────────
-- STEP 2: Add data to the table
-- ────────────────────────────────────────────────────────────
-- INSERT INTO means: "Add a new row of data to this table."
-- Each row is one student.

INSERT INTO students VALUES (1, 'Amina Nalwanga',  'Kampala');
INSERT INTO students VALUES (2, 'John Okello',     'Nairobi');
INSERT INTO students VALUES (3, 'Grace Mensah',    'Accra');
INSERT INTO students VALUES (4, 'Samuel Osei',     'Kumasi');
INSERT INTO students VALUES (5, 'Fatima Diallo',   'Dakar');
INSERT INTO students VALUES (6, 'Kwame Asante',    'Accra');
INSERT INTO students VALUES (7, 'Ngozi Adeyemi',   'Lagos');
INSERT INTO students VALUES (8, 'Aisha Mwangi',    'Nairobi');


-- ────────────────────────────────────────────────────────────
-- STEP 3: Your first SELECT — see all the data
-- ────────────────────────────────────────────────────────────
-- SELECT is how you ask questions.
-- The * means "give me every column."
-- FROM students means "look in the students table."

SELECT * FROM students;

-- Expected output:
-- id | name             | city
-- ---+------------------+---------
--  1 | Amina Nalwanga  | Kampala
--  2 | John Okello     | Nairobi
--  3 | Grace Mensah    | Accra
--  4 | Samuel Osei     | Kumasi
--  5 | Fatima Diallo   | Dakar
--  6 | Kwame Asante    | Accra
--  7 | Ngozi Adeyemi   | Lagos
--  8 | Aisha Mwangi    | Nairobi


-- ────────────────────────────────────────────────────────────
-- STEP 4: Select specific columns (not all of them)
-- ────────────────────────────────────────────────────────────
-- Instead of *, we list the column names we want.
-- This is more efficient — only fetch what you need.

SELECT name, city FROM students;

-- Expected output:
-- name             | city
-- -----------------+---------
-- Amina Nalwanga  | Kampala
-- John Okello     | Nairobi
-- ...


-- ────────────────────────────────────────────────────────────
-- STEP 5: Filter results with WHERE
-- ────────────────────────────────────────────────────────────
-- WHERE lets you add a condition.
-- "Show me only students from Nairobi."

SELECT * FROM students
WHERE city = 'Nairobi';

-- Expected output:
-- id | name           | city
-- ---+----------------+---------
--  2 | John Okello   | Nairobi
--  8 | Aisha Mwangi  | Nairobi


-- ────────────────────────────────────────────────────────────
-- STEP 6: Sort the results
-- ────────────────────────────────────────────────────────────
-- ORDER BY sorts the results.
-- ASC = A to Z (ascending), DESC = Z to A (descending)

SELECT * FROM students
ORDER BY name ASC;


-- ────────────────────────────────────────────────────────────
-- STEP 7: Count how many rows exist
-- ────────────────────────────────────────────────────────────
-- COUNT(*) counts how many rows match your query.

SELECT COUNT(*) AS total_students FROM students;

-- Expected output:
-- total_students
-- --------------
--              8


-- ────────────────────────────────────────────────────────────
-- STEP 8: Count students per city
-- ────────────────────────────────────────────────────────────
-- GROUP BY groups identical values so we can count them.

SELECT city, COUNT(*) AS student_count
FROM students
GROUP BY city
ORDER BY student_count DESC;

-- Expected output:
-- city     | student_count
-- ---------+--------------
-- Nairobi  |            2
-- Accra    |            2
-- Kampala  |            1
-- Kumasi   |            1
-- Dakar    |            1
-- Lagos    |            1


-- ────────────────────────────────────────────────────────────
-- CONGRATULATIONS!
-- ────────────────────────────────────────────────────────────
-- You just wrote your first 8 SQL queries!
-- You have learned:
--   CREATE TABLE  → Build a table structure
--   INSERT INTO   → Add data
--   SELECT *      → See all data
--   SELECT col    → See specific columns
--   WHERE         → Filter rows
--   ORDER BY      → Sort results
--   COUNT()       → Count rows
--   GROUP BY      → Group and aggregate
--
-- These are the foundations of SQL.
-- Everything else builds on these concepts.
--
-- → Next Chapter: 01-database-fundamentals/
-- ────────────────────────────────────────────────────────────
