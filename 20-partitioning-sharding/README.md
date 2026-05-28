# Chapter 20 — Partitioning and Sharding

> *"A table with 5 billion rows is slow. The same data split into 60 monthly partitions means most queries only touch one or two partitions — 60x smaller, 60x faster."*

---

## What You Will Learn
- What table partitioning is and why it helps
- Range partitioning — split by date ranges
- List partitioning — split by category
- Hash partitioning — split evenly
- Partition pruning — how the database uses partitions
- What sharding is and how it differs from partitioning

---

## The Problem With Very Large Tables

When a table has hundreds of millions of rows, two things happen:
1. Queries are slow even with indexes — the index itself is huge
2. Maintenance is slow — VACUUM, backups, and drops take forever

**Partitioning** splits one logical table into many physical pieces. Queries that target a specific partition skip the rest entirely.

---

## Range Partitioning — By Date

The most common use case: partition a table by month or year.

```sql
-- Create the partitioned parent table
CREATE TABLE orders (
    order_id      SERIAL,
    customer_id   INTEGER,
    total_amount  DECIMAL(12,2),
    status        VARCHAR(30),
    order_date    DATE NOT NULL,
    created_at    TIMESTAMP DEFAULT NOW()
) PARTITION BY RANGE (order_date);

-- Create partitions for each month
CREATE TABLE orders_2024_01 PARTITION OF orders
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

CREATE TABLE orders_2024_02 PARTITION OF orders
    FOR VALUES FROM ('2024-02-01') TO ('2024-03-01');

CREATE TABLE orders_2024_03 PARTITION OF orders
    FOR VALUES FROM ('2024-03-01') TO ('2024-04-01');

-- ... continue for each month
CREATE TABLE orders_2024_11 PARTITION OF orders
    FOR VALUES FROM ('2024-11-01') TO ('2024-12-01');

CREATE TABLE orders_2024_12 PARTITION OF orders
    FOR VALUES FROM ('2024-12-01') TO ('2025-01-01');

-- Catch-all for future data
CREATE TABLE orders_default PARTITION OF orders DEFAULT;

-- Insert works the same — PostgreSQL routes to the right partition automatically
INSERT INTO orders (customer_id, total_amount, status, order_date)
VALUES (1, 85000, 'completed', '2024-11-15');
-- This row goes into orders_2024_11 automatically

-- Query works the same — but only scans relevant partitions
SELECT * FROM orders WHERE order_date >= '2024-11-01' AND order_date < '2024-12-01';
-- PostgreSQL only reads orders_2024_11 (partition pruning)
```

---

## Partition Pruning

Partition pruning is when the database skips irrelevant partitions.

```sql
-- This query only scans orders_2024_11 (NOT all 12 monthly partitions)
EXPLAIN SELECT * FROM orders WHERE order_date = '2024-11-15';

-- Output:
-- Append
--   ->  Seq Scan on orders_2024_11
--         Filter: (order_date = '2024-11-15')
-- (orders_2024_01 through orders_2024_10 and orders_2024_12 are not listed — skipped)

-- This query scans ALL partitions (no partition filter — no pruning)
SELECT * FROM orders WHERE customer_id = 4281;
-- If you query by customer_id frequently, add an index on each partition
CREATE INDEX ON orders (customer_id);  -- creates indexes on all partitions
```

---

## List Partitioning — By Category

```sql
-- Partition by country (or region)
CREATE TABLE customers (
    customer_id  SERIAL,
    first_name   VARCHAR(100),
    last_name    VARCHAR(100),
    email        VARCHAR(200),
    country      VARCHAR(100) NOT NULL
) PARTITION BY LIST (country);

CREATE TABLE customers_east_africa PARTITION OF customers
    FOR VALUES IN ('Uganda', 'Kenya', 'Tanzania', 'Rwanda', 'Burundi', 'Ethiopia');

CREATE TABLE customers_west_africa PARTITION OF customers
    FOR VALUES IN ('Ghana', 'Nigeria', 'Senegal', 'Ivory Coast', 'Cameroon');

CREATE TABLE customers_other PARTITION OF customers DEFAULT;

-- Query: only scans customers_east_africa
SELECT * FROM customers WHERE country = 'Uganda';
```

---

## Hash Partitioning — Even Distribution

When you have no natural partition key, hash partitioning distributes rows evenly.

```sql
-- Hash partition into 8 buckets
CREATE TABLE events (
    event_id    BIGSERIAL,
    user_id     INTEGER NOT NULL,
    event_type  VARCHAR(50),
    event_time  TIMESTAMP
) PARTITION BY HASH (user_id);

CREATE TABLE events_p0 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 0);
CREATE TABLE events_p1 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 1);
CREATE TABLE events_p2 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 2);
CREATE TABLE events_p3 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 3);
CREATE TABLE events_p4 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 4);
CREATE TABLE events_p5 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 5);
CREATE TABLE events_p6 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 6);
CREATE TABLE events_p7 PARTITION OF events FOR VALUES WITH (MODULUS 8, REMAINDER 7);
-- Each user_id goes to one consistent bucket (HASH(user_id) mod 8)
```

---

## Adding and Dropping Partitions

The biggest operational benefit of partitioning: dropping old data is instant.

```sql
-- Add a new partition for the upcoming month
CREATE TABLE orders_2025_01 PARTITION OF orders
    FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

-- Drop old data instantly (no DELETE, no VACUUM needed — just drop the partition)
DROP TABLE orders_2022_01;   -- drops the entire January 2022 partition instantly
-- vs: DELETE FROM orders WHERE order_date < '2022-02-01'; -- could take hours!

-- Detach a partition (it becomes a standalone table)
ALTER TABLE orders DETACH PARTITION orders_2024_01;
-- orders_2024_01 is now an independent table, no longer part of orders
-- You can archive it, copy it to cold storage, etc.
```

---

## Indexes on Partitioned Tables

```sql
-- Creating an index on the parent table creates indexes on all partitions
CREATE INDEX ON orders (order_date);       -- indexes all partitions
CREATE INDEX ON orders (customer_id);      -- indexes all partitions

-- Each partition can also have its own unique index
ALTER TABLE orders_2024_11 ADD PRIMARY KEY (order_id);
```

---

## What Is Sharding?

**Partitioning** splits a table across multiple physical files on **one server**.

**Sharding** splits a table across **multiple servers** (nodes).

```
Partitioning:                    Sharding:
┌──────────────────────────┐     ┌───────────┐  ┌───────────┐  ┌───────────┐
│  Server 1                │     │ Server 1  │  │ Server 2  │  │ Server 3  │
│  ├── orders_2024_01      │     │ orders    │  │ orders    │  │ orders    │
│  ├── orders_2024_02      │     │ users 1-  │  │ users 4M- │  │ users 8M- │
│  └── orders_2024_03      │     │ 4,000,000 │  │ 8,000,000 │  │ 12,000,000│
└──────────────────────────┘     └───────────┘  └───────────┘  └───────────┘
One server, multiple files       One table, distributed across 3 servers
```

Sharding is complex and only needed at massive scale (hundreds of millions of rows, huge write throughput). Most applications never need it. Tools like Citus (PostgreSQL extension), Vitess (MySQL), or managed services (PlanetScale, CockroachDB) handle sharding for you.

---

## When to Partition

Use partitioning when:
- Your table has more than ~100 million rows AND you regularly query by a date or category
- You need to delete old data quickly (drop a partition instead of DELETE)
- You want to archive old data (detach old partitions)
- You're hitting disk or memory limits for a single table

Do NOT partition when:
- Your table is small (partitioning adds overhead for small tables)
- You don't have a clear partition key
- Most queries don't filter on the partition key (partition pruning won't help)

---

## Practice Exercises

1. Create a range-partitioned `logs` table partitioned by month. Add partitions for all 12 months of 2024.
2. Write the command to add a 2025-01 partition to the table above.
3. You need to delete all logs from 2022. Write the command to do this instantly (without a row-by-row DELETE).
4. Create a list-partitioned `products` table, partitioned by category: one partition for 'Food', one for 'Electronics', one for 'Clothing', and a default for everything else.
5. Explain the difference between partitioning and sharding, and give one scenario where you would use each.

---

## Next: [Chapter 21 — Security and Permissions](../21-security-permissions/README.md)
