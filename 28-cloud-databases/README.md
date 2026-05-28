# Chapter 28 — Cloud Databases

> *"Cloud databases remove the burden of installation, backups, scaling, and maintenance. You pay for what you use and focus on querying, not managing servers."*

---

## What You Will Learn
- What cloud databases offer vs self-hosted
- BigQuery — Google's serverless data warehouse
- Snowflake — the cloud data warehouse standard
- Amazon Redshift — AWS's data warehouse
- Amazon RDS and Aurora — managed PostgreSQL/MySQL
- How to connect and query each from Python

---

## Cloud vs Self-Hosted

| | Self-Hosted | Cloud (Managed) |
|---|---|---|
| Setup | Install and configure yourself | Click to create |
| Backups | Your responsibility | Automatic |
| Scaling | Add servers manually | Auto-scales |
| Maintenance | Updates, vacuuming, monitoring | Handled by provider |
| Cost | Server costs + your time | Pay-per-query or per hour |
| Control | Full | Limited (but usually enough) |

For most teams, managed cloud databases save significant time and reduce risk.

---

## BigQuery (Google Cloud)

BigQuery is Google's serverless, fully managed data warehouse. You pay per query (per TB of data scanned). There is no server to manage and no limit on how large your data can be.

### Key concepts

```sql
-- Tables are organized: project.dataset.table
SELECT * FROM `my-project.retail_data.orders` LIMIT 100;

-- Partition tables by date (reduces cost — only scans relevant partitions)
CREATE TABLE `my-project.retail_data.orders`
PARTITION BY DATE(order_date)
AS SELECT * FROM `my-project.staging.raw_orders`;

-- Cluster tables (further reduces cost for common filter columns)
CREATE TABLE `my-project.retail_data.orders`
PARTITION BY DATE(order_date)
CLUSTER BY customer_id, status
AS SELECT * FROM `my-project.staging.raw_orders`;

-- Cost estimate before running (important — BigQuery charges per TB scanned)
-- Use the "Bytes processed" estimate in the BigQuery console before running

-- Query data in Google Cloud Storage (no load needed)
SELECT * FROM `my-project.retail_data.orders`
WHERE order_date = '2024-11-15';
```

### BigQuery-specific functions

```sql
-- Arrays and repeated fields
SELECT order_id, item
FROM `project.dataset.orders`, UNNEST(items) AS item;

-- Approximate aggregation (faster, 99%+ accurate)
SELECT APPROX_COUNT_DISTINCT(customer_id) AS unique_customers FROM orders;
SELECT APPROX_QUANTILES(total_amount, 4) AS quartiles FROM orders;

-- ML inside SQL (BigQuery ML)
CREATE OR REPLACE MODEL `project.dataset.customer_churn_model`
OPTIONS (model_type='logistic_reg', input_label_cols=['churned'])
AS SELECT feature1, feature2, churned FROM training_data;

-- Predict using the model
SELECT predicted_churned, * FROM ML.PREDICT(MODEL `project.dataset.customer_churn_model`,
  (SELECT feature1, feature2 FROM customers WHERE last_order_date < '2024-10-01')
);
```

### Connecting from Python

```python
from google.cloud import bigquery

client = bigquery.Client()

query = """
    SELECT country, SUM(total_amount) AS revenue
    FROM `my-project.retail.orders`
    WHERE order_date >= '2024-01-01'
    GROUP BY country
    ORDER BY revenue DESC
"""
df = client.query(query).to_dataframe()
print(df)
```

---

## Snowflake

Snowflake separates storage and compute — you can scale them independently. Known for its ease of use and powerful SQL features.

### Key concepts

```sql
-- Warehouses = compute clusters (you start and stop them)
USE WAREHOUSE my_compute_xl;   -- switch to a larger warehouse for heavy queries
USE WAREHOUSE my_compute_xs;   -- switch back to small for light work

-- Databases and schemas
USE DATABASE retail;
USE SCHEMA public;

-- Zero-copy cloning (create a copy instantly, no storage cost until changes are made)
CREATE TABLE orders_backup CLONE orders;
CREATE DATABASE retail_dev CLONE retail;

-- Time travel (query historical data)
SELECT * FROM orders AT (OFFSET => -3600);  -- 1 hour ago
SELECT * FROM orders BEFORE (TIMESTAMP => '2024-11-01');

-- Streams (track changes in a table for incremental processing)
CREATE STREAM orders_changes ON TABLE orders;
SELECT * FROM orders_changes WHERE METADATA$ACTION = 'INSERT';

-- Tasks (scheduled SQL jobs)
CREATE TASK daily_summary
    WAREHOUSE = my_warehouse
    SCHEDULE = 'USING CRON 0 6 * * * UTC'  -- daily at 6am UTC
AS
    INSERT INTO daily_orders_summary
    SELECT DATE(order_date), COUNT(*), SUM(total_amount)
    FROM orders
    WHERE DATE(order_date) = CURRENT_DATE - 1
    GROUP BY DATE(order_date);
```

### Connecting from Python

```python
import snowflake.connector
import pandas as pd

conn = snowflake.connector.connect(
    user='paul',
    password='yourpassword',
    account='your-account-id',
    warehouse='my_warehouse',
    database='retail',
    schema='public'
)

cursor = conn.cursor()
cursor.execute("SELECT country, SUM(total_amount) FROM orders GROUP BY country ORDER BY 2 DESC")
df = cursor.fetch_pandas_all()
print(df)
```

---

## Amazon Redshift

AWS's data warehouse, tightly integrated with the AWS ecosystem (S3, Glue, Athena, Sagemaker).

### Key concepts

```sql
-- Distribution styles (how rows are distributed across nodes)
CREATE TABLE orders (
    order_id     INTEGER,
    customer_id  INTEGER,
    total_amount DECIMAL(12,2),
    order_date   DATE
)
DISTKEY (customer_id)       -- distribute by customer_id (join with customers will be fast)
SORTKEY (order_date);       -- sort rows by date (range scans will be fast)

-- Load from S3
COPY orders FROM 's3://my-bucket/orders/2024/'
IAM_ROLE 'arn:aws:iam::123456789:role/RedshiftRole'
FORMAT AS CSV IGNOREHEADER 1;

-- VACUUM — reclaims space from deleted rows (run periodically)
VACUUM orders;

-- ANALYZE — update statistics
ANALYZE orders;

-- Redshift Spectrum — query data directly in S3
CREATE EXTERNAL TABLE spectrum_schema.raw_orders (
    order_id     INTEGER,
    total_amount DECIMAL(12,2),
    order_date   TEXT
)
STORED AS PARQUET
LOCATION 's3://my-data-lake/orders/';

SELECT * FROM spectrum_schema.raw_orders WHERE order_date = '2024-11-15';
```

---

## Amazon RDS and Aurora — Managed PostgreSQL/MySQL

RDS is managed PostgreSQL or MySQL. You get all the SQL you know, without managing the server.

```python
import psycopg2

# Same connection as regular PostgreSQL — RDS is just hosted PostgreSQL
conn = psycopg2.connect(
    host='mydb.cluster-xyz.us-east-1.rds.amazonaws.com',
    port=5432,
    database='sql_made_simple',
    user='paul',
    password='yourpassword'
)
# All your regular SQL works exactly the same
```

**Aurora PostgreSQL** is a cloud-native version of PostgreSQL that is 3x faster and automatically scales storage. Use Aurora when you need PostgreSQL at production scale.

---

## Choosing a Cloud Database

| Need | Choice |
|---|---|
| Need standard PostgreSQL on the cloud | Amazon RDS (PostgreSQL) or Cloud SQL |
| Need managed PostgreSQL with auto-scaling | Amazon Aurora PostgreSQL |
| Analytics on large data, Google Cloud | BigQuery |
| Analytics on large data, AWS | Redshift |
| Analytics on large data, any cloud | Snowflake |
| Simple key-value at scale | DynamoDB (AWS) or Firestore (Google) |

---

## Practice Exercises

1. Research: What is the difference between BigQuery's on-demand pricing (per TB scanned) and flat-rate pricing? When would you choose each?
2. Write a BigQuery-compatible SQL query that reads from a partitioned table and only scans data for November 2024 (to minimize costs).
3. What is Snowflake's "time travel" feature? Give one practical use case where you would use it.
4. What is the difference between Amazon RDS and Amazon Aurora? Give one scenario where Aurora is the better choice.

---

## Next: [Chapter 29 — Interview Preparation](../29-interview-preparation/README.md)
