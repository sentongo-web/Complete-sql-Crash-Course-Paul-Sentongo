# What Is SQL?

> *"SQL is the language of data. Learn it once, use it everywhere."*
> — Paul Sentongo

---

## What You Will Learn

- What SQL is, in plain English
- What a database is, using everyday analogies
- Why SQL is one of the most valuable skills you can learn
- Where SQL is used in the real world
- The difference between SQL and a programming language

---

## Baby-Simple Explanation

**SQL** stands for **Structured Query Language**.

Imagine you have a very organized assistant. This assistant has access to millions of files stored in hundreds of filing cabinets. You want to find information from those files. You speak to the assistant using a simple language, and the assistant finds exactly what you need.

That language is **SQL**.

The filing cabinets full of organized information? That is a **database**.

---

## Real-World Analogy: The Library

Think of a **database** as a large **public library**.

| Library Concept | Database Concept |
|---|---|
| The library building | The database |
| A section of the library (fiction, science, etc.) | A schema or category |
| A shelf of books | A table |
| One specific book | One row (record) |
| A property of a book (title, author, year) | A column (field) |
| The library catalog system | An index |
| The librarian who finds your book | The database engine |
| The request you make to the librarian | A SQL query |

So when you write SQL, you are **asking the librarian a question** — and the librarian searches the library and brings back exactly what you asked for.

```
You → "Find me all books by Chinua Achebe published after 1960"
SQL → SELECT * FROM books WHERE author = 'Chinua Achebe' AND year > 1960;
```

Simple. Powerful. Beautiful.

---

## Why SQL Matters

Here is why SQL is one of the most valuable skills in the world today:

### 1. Everything runs on databases

Every digital system stores data somewhere:
- Your bank stores your transactions in a database
- Instagram stores every post, like, and comment in a database
- Your hospital stores patient records in a database
- An online store stores products, orders, and customers in a database
- The government stores tax records, birth certificates, ID numbers in databases

**If data exists anywhere, SQL is probably how someone retrieves it.**

### 2. SQL is used in almost every tech job

You do not need to be a "developer" to use SQL. SQL is used by:

| Role | How They Use SQL |
|---|---|
| Data Analyst | Pulling data for reports and dashboards |
| Data Scientist | Getting training data, feature engineering |
| Data Engineer | Building data pipelines and warehouses |
| Backend Developer | Building APIs that read/write from databases |
| BI Analyst | Writing queries for dashboards (Tableau, Power BI) |
| Finance Analyst | Querying financial data |
| Marketing Analyst | Measuring campaign performance |
| Product Manager | Understanding user behavior data |
| Researcher | Analyzing datasets |

### 3. SQL is simple to start

Unlike programming languages like Python or Java, SQL reads almost like plain English:

```sql
SELECT first_name, last_name
FROM customers
WHERE country = 'Uganda'
ORDER BY last_name;
```

Even without knowing SQL, you can probably guess what this does: *"Get the first and last name from the customers list, but only for customers from Uganda, sorted by last name."*

That is SQL. And you are going to learn to write it confidently.

---

## SQL vs Programming Languages

A common question: **Is SQL a programming language?**

SQL is a **query language** — it is designed specifically to retrieve and manipulate data in databases. It is not a general-purpose programming language like Python, but it is a language in its own right.

| SQL | Python / Java |
|---|---|
| Designed to query databases | General-purpose programming |
| Declarative (tell it WHAT you want) | Imperative (tell it HOW to do it) |
| Runs on a database engine | Runs on a computer |
| Very readable by non-coders | Requires more coding knowledge |

You can use SQL **alone** or **combined with Python** (which we cover later in this repository).

---

## Real-World Examples of SQL in Action

### Example 1 — A Supermarket
A manager at Nakumatt wants to know: *"Which products sold the most last month?"*

```sql
SELECT product_name, SUM(quantity_sold) AS total_sold
FROM sales
WHERE sale_month = 'November 2024'
GROUP BY product_name
ORDER BY total_sold DESC
LIMIT 10;
```

Result:
```
product_name          | total_sold
----------------------|----------
Unga Pembe Flour 2kg  | 12,450
Cowboy Cooking Fat    |  9,820
Tusker Lager 500ml    |  8,301
...
```

### Example 2 — A Hospital
A nurse wants to find all patients who missed their appointment last week:

```sql
SELECT patient_name, doctor_name, appointment_date
FROM appointments
WHERE status = 'no_show'
AND appointment_date BETWEEN '2024-11-01' AND '2024-11-07';
```

### Example 3 — A Bank
A fraud analyst wants to find suspicious transactions — large amounts sent at unusual hours:

```sql
SELECT account_number, amount, transaction_time
FROM transactions
WHERE amount > 5000000
AND EXTRACT(HOUR FROM transaction_time) BETWEEN 0 AND 4
ORDER BY amount DESC;
```

---

## The 5 Main Things SQL Can Do

SQL has five main types of commands, organized into groups:

### 1. DQL — Data Query Language
**Ask questions about data.**

```sql
SELECT * FROM customers;
```

### 2. DDL — Data Definition Language
**Create, change, or delete tables and databases.**

```sql
CREATE TABLE customers (...);
ALTER TABLE customers ADD COLUMN phone TEXT;
DROP TABLE customers;
```

### 3. DML — Data Manipulation Language
**Add, update, or delete rows of data.**

```sql
INSERT INTO customers VALUES (...);
UPDATE customers SET country = 'Kenya' WHERE customer_id = 5;
DELETE FROM customers WHERE customer_id = 5;
```

### 4. DCL — Data Control Language
**Control who can access what data.**

```sql
GRANT SELECT ON customers TO analyst_user;
REVOKE DELETE ON customers FROM junior_staff;
```

### 5. TCL — Transaction Control Language
**Control groups of operations (like making a bank transfer).**

```sql
BEGIN;
  UPDATE accounts SET balance = balance - 100000 WHERE account_id = 1;
  UPDATE accounts SET balance = balance + 100000 WHERE account_id = 2;
COMMIT;
```

Don't worry if these look unfamiliar — we will cover each one step by step.

---

## A Quick History of SQL

- **1970** — Edgar F. Codd at IBM proposes the relational model for databases
- **1974** — SQL is invented at IBM (originally called SEQUEL)
- **1979** — Oracle releases the first commercial SQL database
- **1986** — SQL becomes an ANSI standard
- **1989** — PostgreSQL project begins
- **1995** — MySQL released as open-source
- **2000s** — SQL in the web era (every website uses a database)
- **2010s** — Big data and cloud SQL (BigQuery, Snowflake, Redshift)
- **Today** — SQL is used by hundreds of millions of people worldwide

SQL is over 50 years old and is **more popular than ever**. It is not going away. It is the language of data.

---

## Summary

| Concept | What It Means |
|---|---|
| SQL | The language you use to talk to databases |
| Database | An organized collection of data (like a library) |
| Table | A spreadsheet-like structure with rows and columns |
| Query | A question or instruction you give to the database |
| Database Engine | The software that runs the database (PostgreSQL, MySQL, etc.) |

---

## ✅ Key Takeaways

- SQL = Structured Query Language — the language of data
- A database stores organized information in tables
- SQL lets you ask questions, add data, update data, and delete data
- SQL is used in almost every industry and tech role
- SQL reads almost like plain English

---

## 👉 Next: [Installing Databases](installing-databases.md)

Now that you know what SQL is, let's get you set up with a database so you can start running actual queries.
