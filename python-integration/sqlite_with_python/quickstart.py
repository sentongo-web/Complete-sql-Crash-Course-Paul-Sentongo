"""
File: python-integration/sqlite_with_python/quickstart.py
Author: Paul Sentongo — SQL Made Simple

A gentle introduction to using SQL from Python.
This script creates a small database, inserts data, and runs queries.

How to run:
    python quickstart.py

Requirements:
    pip install pandas

SQLite is built into Python — no installation needed!
"""

import sqlite3
import pandas as pd


# ──────────────────────────────────────────────────────────────
# STEP 1: Connect to a database
# ──────────────────────────────────────────────────────────────
# sqlite3.connect() creates a new file if it doesn't exist.
# This is like opening a notebook and writing in it.

conn = sqlite3.connect("retail_demo.db")

# A cursor is like a pen — it lets you write SQL commands
cursor = conn.cursor()

print("✅ Connected to database: retail_demo.db")


# ──────────────────────────────────────────────────────────────
# STEP 2: Create tables
# ──────────────────────────────────────────────────────────────

cursor.executescript("""
    -- Drop tables if they already exist (for re-running the script)
    DROP TABLE IF EXISTS order_items;
    DROP TABLE IF EXISTS orders;
    DROP TABLE IF EXISTS products;
    DROP TABLE IF EXISTS customers;

    -- Create customers table
    CREATE TABLE customers (
        customer_id   INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name    TEXT NOT NULL,
        last_name     TEXT NOT NULL,
        country       TEXT,
        loyalty_points INTEGER DEFAULT 0
    );

    -- Create products table
    CREATE TABLE products (
        product_id  INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT NOT NULL,
        price       REAL NOT NULL,
        category    TEXT
    );

    -- Create orders table
    CREATE TABLE orders (
        order_id    INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER REFERENCES customers(customer_id),
        order_date  TEXT,
        total       REAL
    );
""")

print("✅ Tables created: customers, products, orders")


# ──────────────────────────────────────────────────────────────
# STEP 3: Insert data
# ──────────────────────────────────────────────────────────────
# IMPORTANT: Use parameterized queries (the ? placeholders)
# NEVER build SQL strings like f"INSERT INTO ... VALUES ('{user_input}')"
# That is vulnerable to SQL injection attacks!

customers = [
    ("Amina",   "Nalwanga", "Uganda",   4200),
    ("John",    "Okello",   "Kenya",    1800),
    ("Grace",   "Mensah",   "Ghana",    950),
    ("Samuel",  "Osei",     "Ghana",    3100),
    ("Michael", "Ssemakula","Uganda",   6300),
]

# executemany inserts all rows at once
cursor.executemany(
    "INSERT INTO customers (first_name, last_name, country, loyalty_points) VALUES (?, ?, ?, ?)",
    customers
)

products = [
    ("Maize Flour 2kg",    8500, "Grains"),
    ("Cooking Oil 2L",    18000, "Cooking"),
    ("Coca-Cola 500ml",    2500, "Beverages"),
    ("Sugar 2kg",          9500, "Cooking"),
    ("Milk 1L",            5500, "Dairy"),
]

cursor.executemany(
    "INSERT INTO products (name, price, category) VALUES (?, ?, ?)",
    products
)

orders = [
    (1, "2024-11-01", 45000),  # Amina's order
    (2, "2024-11-02", 22000),  # John's order
    (5, "2024-11-03", 98000),  # Michael's order
    (1, "2024-11-05", 37000),  # Amina's second order
    (5, "2024-11-08", 145000), # Michael's second order
]

cursor.executemany(
    "INSERT INTO orders (customer_id, order_date, total) VALUES (?, ?, ?)",
    orders
)

# IMPORTANT: Save the changes to disk
conn.commit()

print(f"✅ Inserted {len(customers)} customers, {len(products)} products, {len(orders)} orders")


# ──────────────────────────────────────────────────────────────
# STEP 4: Run SQL queries with Python
# ──────────────────────────────────────────────────────────────
# pandas.read_sql() runs a SQL query and returns a DataFrame
# A DataFrame is like a spreadsheet in Python

print("\n" + "="*50)
print("📊 All Customers")
print("="*50)

df_customers = pd.read_sql("""
    SELECT
        customer_id,
        first_name || ' ' || last_name AS full_name,
        country,
        loyalty_points
    FROM customers
    ORDER BY loyalty_points DESC
""", conn)

print(df_customers.to_string(index=False))


# ──────────────────────────────────────────────────────────────
# STEP 5: More complex queries
# ──────────────────────────────────────────────────────────────

print("\n" + "="*50)
print("📊 Customer Order Summary")
print("="*50)

df_orders = pd.read_sql("""
    SELECT
        c.first_name || ' ' || c.last_name AS customer_name,
        c.country,
        COUNT(o.order_id)       AS total_orders,
        SUM(o.total)            AS total_spent,
        ROUND(AVG(o.total), 2)  AS avg_order_value
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, customer_name, c.country
    ORDER BY total_spent DESC
""", conn)

print(df_orders.to_string(index=False))


print("\n" + "="*50)
print("📊 Top Customers by Spending")
print("="*50)

df_top = pd.read_sql("""
    SELECT
        c.first_name || ' ' || c.last_name AS customer,
        SUM(o.total) AS total_spent
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_id, customer
    ORDER BY total_spent DESC
    LIMIT 5
""", conn)

print(df_top.to_string(index=False))


# ──────────────────────────────────────────────────────────────
# STEP 6: Use pandas to further analyze the data
# ──────────────────────────────────────────────────────────────

print("\n" + "="*50)
print("📊 Country-Level Analysis")
print("="*50)

df_country = pd.read_sql("""
    SELECT country, COUNT(*) AS customers, SUM(loyalty_points) AS total_points
    FROM customers
    GROUP BY country
    ORDER BY customers DESC
""", conn)

# pandas can do more analysis on top of the SQL result
df_country["avg_points_per_customer"] = (
    df_country["total_points"] / df_country["customers"]
).round(0)

print(df_country.to_string(index=False))


# ──────────────────────────────────────────────────────────────
# STEP 7: Parameterized queries (safe from SQL injection)
# ──────────────────────────────────────────────────────────────
# Always use ? (SQLite) or %s (PostgreSQL) for values
# NEVER concatenate user input directly into a SQL string

country_to_filter = "Uganda"  # This could come from user input

# ✅ SAFE: parameterized query
df_filtered = pd.read_sql("""
    SELECT first_name, last_name, loyalty_points
    FROM customers
    WHERE country = ?
    ORDER BY loyalty_points DESC
""", conn, params=[country_to_filter])

print(f"\n📊 Customers from {country_to_filter}:")
print(df_filtered.to_string(index=False))

# ❌ UNSAFE — NEVER DO THIS:
# dangerous_query = f"SELECT * FROM customers WHERE country = '{country_to_filter}'"
# If country_to_filter = "'; DROP TABLE customers; --", it deletes your data!


# ──────────────────────────────────────────────────────────────
# STEP 8: Export query results to CSV
# ──────────────────────────────────────────────────────────────

df_orders.to_csv("customer_order_summary.csv", index=False)
print("\n✅ Saved customer_order_summary.csv")


# ──────────────────────────────────────────────────────────────
# STEP 9: Close the connection
# ──────────────────────────────────────────────────────────────
# Always close connections when done — it's good practice

conn.close()
print("\n✅ Database connection closed.")
print("\n🎉 Done! You just ran SQL from Python!")
print("   Check retail_demo.db and customer_order_summary.csv")
