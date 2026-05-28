# Chapter 22 — SQL with Python

> *"SQL gets the data. Python transforms it, visualizes it, automates it. Together, they cover almost everything you need in data work."*

---

## What You Will Learn
- Connecting to SQLite from Python
- Connecting to PostgreSQL from Python (psycopg2)
- Running SELECT, INSERT, UPDATE, DELETE from Python
- Using SQLAlchemy for a higher-level interface
- Building a simple ETL script
- Parameterized queries and security

---

## Option 1: SQLite — No Server Needed

SQLite is built into Python's standard library. Great for local development and learning.

```python
import sqlite3

# Connect (creates the file if it doesn't exist)
conn = sqlite3.connect('retail.db')
cursor = conn.cursor()

# Create a table
cursor.execute("""
    CREATE TABLE IF NOT EXISTS customers (
        customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name  TEXT NOT NULL,
        last_name   TEXT NOT NULL,
        email       TEXT UNIQUE NOT NULL,
        country     TEXT
    )
""")
conn.commit()

# Insert a row (parameterized — safe from injection)
cursor.execute(
    "INSERT INTO customers (first_name, last_name, email, country) VALUES (?, ?, ?, ?)",
    ('Amina', 'Nalwanga', 'amina@email.com', 'Uganda')
)
conn.commit()

# Insert multiple rows at once
customers = [
    ('John',  'Okello',  'john@email.com',  'Kenya'),
    ('Grace', 'Mensah',  'grace@email.com', 'Ghana'),
    ('Kwame', 'Asante',  'kwame@email.com', 'Ghana'),
]
cursor.executemany(
    "INSERT INTO customers (first_name, last_name, email, country) VALUES (?, ?, ?, ?)",
    customers
)
conn.commit()

# SELECT — fetchall returns a list of tuples
cursor.execute("SELECT * FROM customers WHERE country = ?", ('Uganda',))
rows = cursor.fetchall()
for row in rows:
    print(row)  # (1, 'Amina', 'Nalwanga', 'amina@email.com', 'Uganda')

# SELECT with column names (using row_factory)
conn.row_factory = sqlite3.Row
cursor = conn.cursor()
cursor.execute("SELECT * FROM customers")
rows = cursor.fetchall()
for row in rows:
    print(f"{row['first_name']} {row['last_name']} ({row['country']})")

# Close the connection
conn.close()
```

---

## Option 2: PostgreSQL with psycopg2

```python
import psycopg2

# Connect to PostgreSQL
conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="sql_made_simple",
    user="paul",
    password="yourpassword"
)
cursor = conn.cursor()

# SELECT
cursor.execute("""
    SELECT c.first_name, c.last_name, COUNT(o.order_id) AS order_count
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
    ORDER BY order_count DESC
    LIMIT 10
""")
results = cursor.fetchall()
for row in results:
    print(f"{row[0]} {row[1]}: {row[2]} orders")

# INSERT with parameters (use %s for PostgreSQL, not ?)
cursor.execute(
    "INSERT INTO customers (first_name, last_name, email, country) VALUES (%s, %s, %s, %s)",
    ('Fatima', 'Diallo', 'fatima@email.com', 'Senegal')
)
conn.commit()

# UPDATE
cursor.execute(
    "UPDATE customers SET loyalty_points = loyalty_points + %s WHERE customer_id = %s",
    (500, 1)
)
conn.commit()

# DELETE
cursor.execute("DELETE FROM customers WHERE customer_id = %s", (99,))
conn.commit()

# Use a context manager (auto-commit or rollback)
with conn:
    cursor.execute("UPDATE accounts SET balance = balance - 100000 WHERE account_id = 1")
    cursor.execute("UPDATE accounts SET balance = balance + 100000 WHERE account_id = 2")
# If either statement raises an error, the whole block rolls back

cursor.close()
conn.close()
```

---

## Option 3: SQLAlchemy — The Standard ORM

SQLAlchemy works with PostgreSQL, MySQL, SQLite, and more. It has two layers:
- **Core**: SQL expression language (close to raw SQL)
- **ORM**: maps Python classes to database tables

```python
from sqlalchemy import create_engine, text
import pandas as pd

# Create engine
engine = create_engine('postgresql://paul:password@localhost/sql_made_simple')
# SQLite: engine = create_engine('sqlite:///retail.db')

# Run a query using text() (recommended for raw SQL with SQLAlchemy)
with engine.connect() as conn:
    result = conn.execute(text("""
        SELECT customer_id, first_name, last_name, country
        FROM customers
        WHERE country = :country
        ORDER BY last_name
    """), {"country": "Uganda"})  # parameterized!

    for row in result:
        print(row.first_name, row.last_name)

# Read directly into a pandas DataFrame
df = pd.read_sql(
    "SELECT * FROM orders WHERE order_date >= '2024-11-01'",
    engine
)
print(df.head())
print(df.describe())

# Write a DataFrame back to the database
import pandas as pd
df_new = pd.DataFrame({
    'product_name': ['Maize Flour 5kg', 'Cooking Oil 5L'],
    'unit_price': [20000, 42000],
    'category_id': [1, 4]
})
df_new.to_sql('products', engine, if_exists='append', index=False)
```

---

## Building an ETL Script

```python
import psycopg2
import csv
from datetime import datetime

def run_etl(csv_path: str, db_config: dict):
    conn = psycopg2.connect(**db_config)
    cursor = conn.cursor()

    loaded = 0
    errors = 0

    with open(csv_path, 'r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            try:
                cursor.execute("""
                    INSERT INTO orders (customer_id, total_amount, order_date, status)
                    VALUES (%s, %s, %s, %s)
                    ON CONFLICT (order_id) DO NOTHING
                """, (
                    int(row['customer_id']),
                    float(row['total_amount']),
                    datetime.strptime(row['order_date'], '%Y-%m-%d').date(),
                    row['status']
                ))
                loaded += 1
            except (ValueError, KeyError) as e:
                errors += 1
                print(f"Row error: {e} — {row}")

    conn.commit()
    cursor.close()
    conn.close()

    print(f"ETL complete: {loaded} loaded, {errors} errors")

# Run it
db_config = {
    'host': 'localhost',
    'database': 'sql_made_simple',
    'user': 'paul',
    'password': 'yourpassword'
}
run_etl('data/orders.csv', db_config)
```

---

## Connection Pooling

In production, creating a new database connection for every request is slow. Use a connection pool.

```python
from psycopg2 import pool

# Create a pool of 5-20 connections
connection_pool = pool.ThreadedConnectionPool(
    minconn=5,
    maxconn=20,
    host='localhost',
    database='sql_made_simple',
    user='paul',
    password='yourpassword'
)

def get_customer(customer_id: int):
    conn = connection_pool.getconn()   # borrow a connection
    try:
        cursor = conn.cursor()
        cursor.execute("SELECT * FROM customers WHERE customer_id = %s", (customer_id,))
        return cursor.fetchone()
    finally:
        connection_pool.putconn(conn)  # return it to the pool
```

---

## Practice Exercises

1. Write a Python script using sqlite3 that creates a `products` table, inserts 5 rows, and prints all products where the price is above 10,000.
2. Write a function `get_top_customers(limit: int) -> list` that connects to your database, runs a query to get the top N customers by total spend, and returns the results as a list of dictionaries.
3. Write a script that reads orders from a CSV file and loads them into the database. Skip rows with missing customer_id. Print a summary of how many rows were loaded and how many were skipped.
4. Use pandas `read_sql` to load the retail store dataset into a DataFrame, calculate the average order value per country, and print the result sorted highest first.

---

## Next: [Chapter 23 — SQL with Pandas](../23-sql-with-pandas/README.md)
