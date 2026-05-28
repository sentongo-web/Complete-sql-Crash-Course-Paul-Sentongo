# Chapter 21 — Security and Permissions

> *"A database with every table accessible to every user is a security disaster waiting to happen. Permissions are how you control who can see and change what."*

---

## What You Will Learn
- Users and roles in PostgreSQL
- GRANT and REVOKE — controlling access
- Row-level security — different rows for different users
- SQL injection — how it works and how to prevent it
- Audit logging — tracking who changed what
- Security best practices

---

## Users and Roles

In PostgreSQL, users and roles are the same thing. A role can log in (if created with LOGIN) and can own objects.

```sql
-- Create a role (no login — used as a permission group)
CREATE ROLE data_analyst;
CREATE ROLE data_engineer;
CREATE ROLE app_readonly;

-- Create a user (can log in)
CREATE ROLE amina WITH LOGIN PASSWORD 'strong_password_here';
CREATE ROLE john WITH LOGIN PASSWORD 'another_password';

-- Assign a role to a user
GRANT data_analyst TO amina;
GRANT data_engineer TO john;

-- A user inherits all permissions of their roles
-- amina can do everything a data_analyst can do
```

---

## GRANT — Giving Permissions

```sql
-- Grant SELECT on a specific table
GRANT SELECT ON customers TO data_analyst;
GRANT SELECT ON orders TO data_analyst;

-- Grant multiple privileges at once
GRANT SELECT, INSERT, UPDATE ON orders TO app_readonly;

-- Grant on all tables in a schema
GRANT SELECT ON ALL TABLES IN SCHEMA public TO data_analyst;

-- Grant on future tables too
ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT ON TABLES TO data_analyst;

-- Allow a role to execute a function
GRANT EXECUTE ON FUNCTION loyalty_tier(INTEGER) TO data_analyst;

-- Grant SELECT on a view (without access to the underlying table)
GRANT SELECT ON customer_summary TO data_analyst;
-- data_analyst can see the summary but not raw customer data

-- Allow creating new objects in a schema
GRANT CREATE ON SCHEMA reporting TO data_engineer;

-- Allow a user to grant their permissions to others
GRANT SELECT ON orders TO data_engineer WITH GRANT OPTION;
```

---

## REVOKE — Taking Permissions Away

```sql
-- Remove a specific privilege
REVOKE INSERT ON orders FROM app_readonly;

-- Remove all privileges
REVOKE ALL ON customers FROM data_analyst;

-- Remove a role from a user
REVOKE data_analyst FROM amina;

-- Check current permissions
\dp customers   -- in psql client

-- Or via SQL:
SELECT grantee, privilege_type, table_name
FROM information_schema.role_table_grants
WHERE table_name = 'customers';
```

---

## Principle of Least Privilege

Every user and application should have the minimum permissions needed to do their job.

```sql
-- Web application user — can read and write orders, not delete
CREATE ROLE webapp WITH LOGIN PASSWORD 'webapp_secret';
GRANT SELECT, INSERT, UPDATE ON orders TO webapp;
GRANT SELECT, INSERT ON order_items TO webapp;
GRANT SELECT ON products TO webapp;
GRANT SELECT ON customers TO webapp;
-- webapp cannot DELETE, cannot access system tables, cannot change schema

-- Analyst user — read-only access to non-sensitive tables
CREATE ROLE analyst WITH LOGIN PASSWORD 'analyst_secret';
GRANT SELECT ON orders, order_items, products, categories, stores TO analyst;
REVOKE SELECT ON customers FROM analyst;  -- no access to personal data

-- Admin user — for DBA work only
CREATE ROLE dba WITH LOGIN PASSWORD 'dba_secret' SUPERUSER;
-- Use the superuser account only when absolutely necessary
```

---

## Row-Level Security (RLS)

RLS lets you control which rows a user can see — not just which tables.

```sql
-- Enable row-level security on a table
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Policy: each user can only see their own orders
CREATE POLICY user_own_orders ON orders
    FOR ALL
    TO webapp
    USING (customer_id = current_setting('app.current_customer_id')::INTEGER);

-- The application sets this variable before each request:
-- SET app.current_customer_id = '4281';
-- Then: SELECT * FROM orders;  -- returns only orders for customer 4281

-- Policy: data analysts can only see orders from their region
CREATE POLICY analyst_region ON orders
    FOR SELECT
    TO data_analyst
    USING (
        store_id IN (
            SELECT store_id FROM stores
            WHERE region = current_setting('app.analyst_region')
        )
    );
```

---

## SQL Injection — Understanding the Attack

SQL injection happens when user input is concatenated into a SQL string.

```python
# DANGEROUS CODE (never do this)
username = request.form['username']
query = "SELECT * FROM users WHERE username = '" + username + "'"

# If username = "'; DROP TABLE users; --"
# The query becomes:
# SELECT * FROM users WHERE username = ''; DROP TABLE users; --'
# This executes two statements: the SELECT and the DROP TABLE
```

### How to Prevent It

**1. Always use parameterized queries (placeholders)**

```python
# SAFE: the database handles escaping automatically
cursor.execute("SELECT * FROM users WHERE username = %s", (username,))
```

**2. Use an ORM** — ORMs parameterize by default

```python
# SQLAlchemy (Python)
user = session.query(User).filter(User.username == username).first()
# This generates a parameterized query, never string concatenation
```

**3. Validate and sanitize input at the application layer**

```python
# Validate the type
try:
    customer_id = int(request.args.get('id'))
except ValueError:
    return "Invalid ID", 400
```

**4. Use stored procedures with typed parameters**

```sql
-- The parameter $1 is always treated as data, never as SQL
CREATE OR REPLACE FUNCTION get_user(p_username TEXT)
RETURNS SETOF users LANGUAGE SQL AS $$
    SELECT * FROM users WHERE username = $1;
$$;
```

---

## Audit Logging

Track who changed what and when.

```sql
-- Create an audit log table
CREATE TABLE audit_log (
    log_id      BIGSERIAL PRIMARY KEY,
    table_name  TEXT NOT NULL,
    operation   TEXT NOT NULL,      -- 'INSERT', 'UPDATE', 'DELETE'
    row_id      BIGINT,
    old_data    JSONB,
    new_data    JSONB,
    changed_by  TEXT DEFAULT CURRENT_USER,
    changed_at  TIMESTAMP DEFAULT NOW()
);

-- Trigger function for audit logging
CREATE OR REPLACE FUNCTION log_changes()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_log (table_name, operation, row_id, new_data)
        VALUES (TG_TABLE_NAME, 'INSERT', NEW.customer_id, to_jsonb(NEW));
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_log (table_name, operation, row_id, old_data, new_data)
        VALUES (TG_TABLE_NAME, 'UPDATE', NEW.customer_id, to_jsonb(OLD), to_jsonb(NEW));
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_log (table_name, operation, row_id, old_data)
        VALUES (TG_TABLE_NAME, 'DELETE', OLD.customer_id, to_jsonb(OLD));
    END IF;
    RETURN NEW;
END;
$$;

-- Attach to customers table
CREATE TRIGGER audit_customers
AFTER INSERT OR UPDATE OR DELETE ON customers
FOR EACH ROW EXECUTE FUNCTION log_changes();

-- Query the audit log
SELECT log_id, operation, changed_by, changed_at, old_data->>'email', new_data->>'email'
FROM audit_log
WHERE table_name = 'customers'
ORDER BY changed_at DESC;
```

---

## Security Best Practices Summary

```sql
-- 1. Never use the superuser for application connections
-- Use a role with minimum needed permissions

-- 2. Use strong passwords (enforce with password policies)
ALTER ROLE webapp PASSWORD 'use-a-long-random-password-here';

-- 3. Limit connection count per role
CREATE ROLE webapp CONNECTION LIMIT 20;

-- 4. Use SSL for connections (set in pg_hba.conf)

-- 5. Revoke public access to sensitive tables
REVOKE ALL ON customers FROM PUBLIC;

-- 6. Don't expose internal IDs to users — use views
CREATE VIEW public_orders AS
SELECT order_id, order_date, status, total_amount
FROM orders
WHERE customer_id = current_setting('app.customer_id')::INTEGER;

-- 7. Enable row-level security on multi-tenant tables

-- 8. Audit all changes to sensitive tables (see trigger above)
```

---

## Practice Exercises

1. Create three roles: `app_user` (can SELECT, INSERT, UPDATE on orders and order_items), `analyst` (can SELECT on all tables except users), and `admin` (full access). Create a login user for each role.
2. Write a row-level security policy on a `documents` table that only allows users to see their own documents (where `owner_id = current_user_id`).
3. The following code is vulnerable to SQL injection. Rewrite it safely:
   ```python
   product_id = request.args.get('id')
   query = f"SELECT * FROM products WHERE product_id = {product_id}"
   ```
4. Write a trigger that logs any UPDATE to the `products` table into an `audit_log` table, recording the old and new unit_price.

---

## Next: [Chapter 22 — SQL with Python](../22-sql-with-python/README.md)
