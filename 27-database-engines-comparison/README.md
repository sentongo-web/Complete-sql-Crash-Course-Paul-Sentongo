# Chapter 27 — Database Engines Comparison

> *"SQL databases are not the right tool for every problem. Knowing what each type of database is good at helps you pick the right one — and know when SQL is not the answer."*

---

## What You Will Learn
- Relational databases — the SQL world
- Document databases (MongoDB, Firestore)
- Key-value stores (Redis)
- Columnar databases (BigQuery, Redshift)
- Graph databases (Neo4j)
- Time-series databases (InfluxDB, TimescaleDB)
- When to use each

---

## Relational Databases (SQL)

The default choice. Data is stored in tables with rows and columns. Relationships are enforced with foreign keys.

**Best for:**
- Applications that need strict data consistency (banking, e-commerce, inventory)
- Complex queries involving multiple related tables
- Data that has a clear, consistent structure

**Examples:** PostgreSQL, MySQL, SQLite, Oracle, SQL Server

```sql
-- Strengths: complex relationships, transactions, constraints
SELECT c.name, SUM(o.total) AS lifetime_value
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE c.country = 'Uganda'
GROUP BY c.id
HAVING SUM(o.total) > 100000;
```

---

## Document Databases

Store data as JSON-like documents (objects with nested fields). No fixed schema — each document can have different fields.

**Best for:**
- Flexible or frequently changing data structures
- Content management systems, product catalogs with variable attributes
- Hierarchical data (e.g., a blog post with embedded comments)

**Not good for:**
- Complex joins across documents
- Strict ACID transactions (improving, but still weaker than RDBMS)

**Examples:** MongoDB, Firestore, CouchDB

```javascript
// MongoDB document — a single object, not a row in a table
{
  "_id": "order_1001",
  "customer": {
    "name": "Amina Nalwanga",
    "email": "amina@email.com"
  },
  "items": [
    {"product": "Maize Flour", "qty": 3, "price": 8500},
    {"product": "Cooking Oil", "qty": 1, "price": 18000}
  ],
  "total": 43500,
  "tags": ["bulk", "regular_customer"]
}
```

PostgreSQL can store JSON too (`jsonb` column type) — you get relational + document in one database.

---

## Key-Value Stores

The simplest possible database: a key maps to a value. Extremely fast reads and writes.

**Best for:**
- Caching (store computed results to avoid re-querying)
- Sessions (user is logged in, user's cart)
- Rate limiting (how many requests has this IP made?)
- Leaderboards and counters

**Not good for:**
- Complex queries, relationships, aggregations

**Examples:** Redis, Memcached, DynamoDB (can act as key-value)

```
SET user:4281:session "eyJ0eXAiOiJKV1QiLCJhbGci..."  EX 3600
GET user:4281:session

SET product:P01:stock 250
DECRBY product:P01:stock 3  -- sell 3 items, decrement atomically
GET product:P01:stock       -- 247
```

---

## Columnar / Analytical Databases

In traditional row-based databases, data is stored row by row. In columnar databases, data is stored column by column. This makes aggregating one column (e.g., SUM of revenue) much faster — you only read that one column, not the entire row.

**Best for:**
- Analytics on very large datasets (billions of rows)
- Queries that aggregate a few columns from many rows
- Data warehouses and reporting

**Not good for:**
- Frequent individual row reads/writes (OLTP workloads)

**Examples:** BigQuery, Snowflake, Redshift, ClickHouse, DuckDB

```
Row storage: (id=1, name='Amina', amount=50000), (id=2, name='John', amount=30000)...
             Each row is stored together.

Columnar storage: [1, 2, 3, ...], ['Amina', 'John', 'Grace', ...], [50000, 30000, ...]
                  Each column is stored together.
```

```sql
-- This query only reads the amount column — very fast in columnar storage
SELECT SUM(total_amount) FROM orders;  -- reads 1 column out of 10
-- In row storage, every row (and all 10 columns) are read, even though you need 1
```

---

## Graph Databases

Store data as nodes (things) and edges (relationships). Built for highly connected data where relationships are as important as the data itself.

**Best for:**
- Social networks (friends of friends)
- Fraud detection (transaction networks)
- Recommendation engines (people who bought X also bought Y)
- Knowledge graphs

**Not good for:**
- Standard CRUD operations
- Large analytical queries

**Examples:** Neo4j, Amazon Neptune, ArangoDB

```
// Neo4j — Cypher query language
MATCH (amina:Person {name: 'Amina'})-[:FRIENDS_WITH]->(friend)-[:LIKES]->(product)
WHERE NOT (amina)-[:LIKES]->(product)
RETURN product.name AS recommendation
// "Find products liked by Amina's friends that Amina hasn't liked yet"
```

In PostgreSQL, you can simulate simple graph traversals with recursive CTEs:

```sql
-- Find all employees who report (directly or indirectly) to manager_id = 1
WITH RECURSIVE reports AS (
    SELECT employee_id, first_name, manager_id
    FROM employees WHERE manager_id = 1
    UNION ALL
    SELECT e.employee_id, e.first_name, e.manager_id
    FROM employees e
    JOIN reports r ON e.manager_id = r.employee_id
)
SELECT * FROM reports;
```

---

## Time-Series Databases

Optimized for data that arrives in time order — sensor readings, stock prices, server metrics, IoT data.

**Best for:**
- Server and application monitoring (CPU, memory, requests per second)
- IoT sensor data (temperature, humidity recorded every second)
- Financial market data (stock prices every millisecond)

**Not good for:**
- Relational data, joins between multiple entities

**Examples:** InfluxDB, TimescaleDB (PostgreSQL extension), Prometheus, QuestDB

```sql
-- TimescaleDB (runs on top of PostgreSQL)
CREATE TABLE sensor_readings (
    time        TIMESTAMPTZ NOT NULL,
    sensor_id   INTEGER,
    temperature DECIMAL(5,2),
    humidity    DECIMAL(5,2)
);
SELECT create_hypertable('sensor_readings', 'time');  -- makes it a time-series table

-- Automatic time bucketing
SELECT time_bucket('5 minutes', time) AS bucket,
       AVG(temperature) AS avg_temp
FROM sensor_readings
WHERE sensor_id = 42
GROUP BY bucket
ORDER BY bucket DESC;
```

---

## Summary: Which Database for Which Problem?

| Problem | Database Type | Example |
|---|---|---|
| Web app with users, orders, products | Relational | PostgreSQL, MySQL |
| Product catalog with variable attributes | Document | MongoDB, or PostgreSQL jsonb |
| User sessions, caching | Key-value | Redis |
| Analytics on millions of rows | Columnar | BigQuery, DuckDB |
| Social network, recommendations | Graph | Neo4j |
| Server metrics, IoT sensors | Time-series | TimescaleDB, InfluxDB |

---

## The Practical Advice

Most applications need only a relational database. PostgreSQL can handle:
- Standard relational data
- JSON documents (jsonb)
- Time-series data (TimescaleDB extension)
- Full-text search (built-in)
- Graph traversal (recursive CTEs)

Reach for a specialized database only when you have a specific, measured need that a relational database genuinely cannot meet.

---

## Next: [Chapter 28 — Cloud Databases](../28-cloud-databases/README.md)
