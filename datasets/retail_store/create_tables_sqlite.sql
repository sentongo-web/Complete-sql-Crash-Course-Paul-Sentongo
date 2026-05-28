-- ============================================================
-- File: datasets/retail_store/create_tables_sqlite.sql
-- SQLite version — no server needed, works everywhere
-- Author: Paul Sentongo — SQL Made Simple
-- ============================================================

-- SQLite differences from PostgreSQL:
-- • No SERIAL — use INTEGER PRIMARY KEY AUTOINCREMENT
-- • No BOOLEAN — use INTEGER (0/1)
-- • No DECIMAL — use REAL or NUMERIC
-- • Dates stored as TEXT in ISO format ('YYYY-MM-DD')
-- • No schemas — just tables

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS stores;

CREATE TABLE stores (
    store_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    store_name  TEXT NOT NULL,
    city        TEXT NOT NULL,
    country     TEXT DEFAULT 'Uganda',
    phone       TEXT,
    opened_date TEXT   -- stored as 'YYYY-MM-DD'
);

CREATE TABLE employees (
    employee_id INTEGER PRIMARY KEY AUTOINCREMENT,
    store_id    INTEGER REFERENCES stores(store_id),
    first_name  TEXT NOT NULL,
    last_name   TEXT NOT NULL,
    role        TEXT,
    salary      REAL,
    hire_date   TEXT,
    is_active   INTEGER DEFAULT 1    -- 1=true, 0=false
);

CREATE TABLE customers (
    customer_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name     TEXT NOT NULL,
    last_name      TEXT NOT NULL,
    email          TEXT UNIQUE,
    phone          TEXT,
    city           TEXT,
    country        TEXT DEFAULT 'Uganda',
    date_of_birth  TEXT,
    loyalty_points INTEGER DEFAULT 0,
    created_at     TEXT DEFAULT (datetime('now'))
);

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    category_name TEXT NOT NULL UNIQUE,
    description   TEXT
);

CREATE TABLE products (
    product_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id    INTEGER REFERENCES categories(category_id),
    product_name   TEXT NOT NULL,
    supplier       TEXT,
    unit_price     REAL NOT NULL,
    cost_price     REAL,
    stock_quantity INTEGER DEFAULT 0,
    is_available   INTEGER DEFAULT 1
);

CREATE TABLE orders (
    order_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id     INTEGER REFERENCES customers(customer_id),
    store_id        INTEGER REFERENCES stores(store_id),
    employee_id     INTEGER REFERENCES employees(employee_id),
    order_date      TEXT NOT NULL,
    status          TEXT DEFAULT 'completed',
    payment_method  TEXT DEFAULT 'cash',
    total_amount    REAL NOT NULL,
    discount_amount REAL DEFAULT 0
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id      INTEGER REFERENCES orders(order_id),
    product_id    INTEGER REFERENCES products(product_id),
    quantity      INTEGER NOT NULL,
    unit_price    REAL NOT NULL,
    subtotal      REAL NOT NULL
);

-- Useful indexes
CREATE INDEX idx_orders_customer   ON orders(customer_id);
CREATE INDEX idx_orders_date       ON orders(order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_products_category ON products(category_id);

SELECT 'SQLite schema created!' AS status;
