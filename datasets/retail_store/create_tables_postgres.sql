-- ============================================================
-- File: datasets/retail_store/create_tables_postgres.sql
-- Dataset: Retail Store (East African context)
-- Author: Paul Sentongo
-- Description: Creates all tables for the retail store dataset.
--              Suitable for all chapters in beginner to advanced track.
-- ============================================================

-- Clean up if re-running
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS stores CASCADE;

-- ─────────────────────────────────────────────────────────────
-- TABLE: stores
-- Represents physical store locations
-- ─────────────────────────────────────────────────────────────
CREATE TABLE stores (
    store_id    SERIAL PRIMARY KEY,
    store_name  VARCHAR(200) NOT NULL,
    city        VARCHAR(100) NOT NULL,
    country     VARCHAR(100) NOT NULL DEFAULT 'Uganda',
    phone       VARCHAR(20),
    opened_date DATE
);

-- ─────────────────────────────────────────────────────────────
-- TABLE: employees
-- Store staff
-- ─────────────────────────────────────────────────────────────
CREATE TABLE employees (
    employee_id   SERIAL PRIMARY KEY,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    role          VARCHAR(100),
    store_id      INTEGER REFERENCES stores(store_id),
    hire_date     DATE,
    salary        DECIMAL(12, 2),
    is_active     BOOLEAN DEFAULT TRUE
);

-- ─────────────────────────────────────────────────────────────
-- TABLE: customers
-- People who buy from the store
-- ─────────────────────────────────────────────────────────────
CREATE TABLE customers (
    customer_id    SERIAL PRIMARY KEY,
    first_name     VARCHAR(100) NOT NULL,
    last_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(200) UNIQUE,
    phone          VARCHAR(20),
    city           VARCHAR(100),
    country        VARCHAR(100) DEFAULT 'Uganda',
    date_of_birth  DATE,
    loyalty_points INTEGER DEFAULT 0,
    created_at     TIMESTAMP DEFAULT NOW()
);

-- ─────────────────────────────────────────────────────────────
-- TABLE: categories
-- Product categories (e.g., "Beverages", "Grains", "Personal Care")
-- ─────────────────────────────────────────────────────────────
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(150) NOT NULL UNIQUE,
    description   TEXT
);

-- ─────────────────────────────────────────────────────────────
-- TABLE: products
-- Items sold in the store
-- ─────────────────────────────────────────────────────────────
CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(200) NOT NULL,
    category_id   INTEGER REFERENCES categories(category_id),
    unit_price    DECIMAL(10, 2) NOT NULL,
    cost_price    DECIMAL(10, 2),
    stock_quantity INTEGER DEFAULT 0,
    unit          VARCHAR(50),         -- kg, litre, piece, pack
    supplier      VARCHAR(200),
    is_available  BOOLEAN DEFAULT TRUE
);

-- ─────────────────────────────────────────────────────────────
-- TABLE: orders
-- One row per purchase transaction
-- ─────────────────────────────────────────────────────────────
CREATE TABLE orders (
    order_id        SERIAL PRIMARY KEY,
    customer_id     INTEGER REFERENCES customers(customer_id),
    employee_id     INTEGER REFERENCES employees(employee_id),
    store_id        INTEGER REFERENCES stores(store_id),
    order_date      TIMESTAMP DEFAULT NOW(),
    payment_method  VARCHAR(50),        -- 'cash', 'mobile_money', 'card'
    total_amount    DECIMAL(12, 2),
    discount_amount DECIMAL(10, 2) DEFAULT 0,
    status          VARCHAR(50) DEFAULT 'completed'  -- 'pending', 'completed', 'cancelled'
);

-- ─────────────────────────────────────────────────────────────
-- TABLE: order_items
-- One row per product in an order
-- (An order can have multiple products)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE order_items (
    item_id      SERIAL PRIMARY KEY,
    order_id     INTEGER REFERENCES orders(order_id),
    product_id   INTEGER REFERENCES products(product_id),
    quantity     INTEGER NOT NULL,
    unit_price   DECIMAL(10, 2) NOT NULL,   -- price at time of sale
    subtotal     DECIMAL(12, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);

-- ─────────────────────────────────────────────────────────────
-- INDEXES for performance (we'll explain these in Chapter 14)
-- ─────────────────────────────────────────────────────────────
CREATE INDEX idx_orders_customer_id    ON orders(customer_id);
CREATE INDEX idx_orders_order_date     ON orders(order_date);
CREATE INDEX idx_order_items_order_id  ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_products_category_id  ON products(category_id);
CREATE INDEX idx_customers_country     ON customers(country);

-- ─────────────────────────────────────────────────────────────
-- COMMENTS (documentation in the database itself)
-- ─────────────────────────────────────────────────────────────
COMMENT ON TABLE customers    IS 'Retail store customers — people who make purchases';
COMMENT ON TABLE products     IS 'All products available for sale in the store';
COMMENT ON TABLE orders       IS 'Purchase transactions — one row per checkout';
COMMENT ON TABLE order_items  IS 'Products within each order — one row per product per order';
COMMENT ON COLUMN orders.payment_method IS 'Payment method: cash, mobile_money, or card';

-- ─────────────────────────────────────────────────────────────
-- SCHEMA COMPLETE
-- Next: Run insert_data_postgres.sql to load sample data
-- ─────────────────────────────────────────────────────────────
SELECT 'Retail store schema created successfully!' AS status;
