# Datasets Overview

**SQL Made Simple — Paul Sentongo**

All datasets use East African names, cities, and currencies (UGX — Ugandan Shillings) where applicable. They are designed to reflect real business scenarios you would encounter working in Africa or for African-focused organisations.

---

## Available Datasets

### 1. Retail Store — Sentongo Mart ⭐ PRIMARY
**Folder:** `retail_store/`
**Use from:** Chapter 01 onwards

A fictional grocery/FMCG retail chain operating across East Africa. Modelled on real supermarket chains in Kampala.

| Table | Rows | Description |
|---|---|---|
| stores | 5 | Branches in Uganda, Kenya |
| employees | 10 | Store staff with roles, salaries |
| customers | 20 | Shoppers across East Africa |
| categories | 9 | Product categories |
| products | 28 | Real FMCG brands (Mukwano, Lato, Riham…) |
| orders | 61 | Sales transactions |
| order_items | 50+ | Line items per order |

**Available formats:** PostgreSQL, SQLite, CSV

---

### 2. Kampala General Hospital
**Folder:** `hospital/`
**Use from:** Chapter 05 onwards

A fictional government hospital in Kampala. Exercises focus on healthcare analytics: appointment management, patient history, doctor workload, revenue, and no-show analysis.

| Table | Rows | Description |
|---|---|---|
| departments | 8 | Hospital departments |
| doctors | 8 | Doctors with specialisations |
| patients | 20 | Patients from across Uganda |
| appointments | 35 | Scheduled/completed/cancelled visits |
| diagnoses | 10 | ICD-coded diagnoses |
| prescriptions | 7 | Medication prescriptions |

---

### 3. EastAfrica Bank
**Folder:** `banking/`
**Use from:** Chapter 06 onwards

A fictional commercial bank operating in East and West Africa. Exercises focus on fraud detection, transaction analysis, account management, and customer segmentation. Includes intentionally suspicious transactions for fraud analysis exercises.

| Table | Rows | Description |
|---|---|---|
| branches | 6 | Bank branches (Uganda, Kenya, Rwanda) |
| bank_customers | 15 | Account holders |
| accounts | 16 | Checking, savings, business accounts |
| transactions | 39 | Deposits, withdrawals, transfers |
| fraud_flags | 5 | Flagged suspicious transactions |

**Notable:** 5 suspicious transactions occur between midnight and 5 AM — perfect for fraud detection exercises.

---

### 4. School System *(Coming in Phase 3)*
**Folder:** `school/`

Secondary school management system. Exercises: student performance analysis, teacher workloads, fee collection tracking, at-risk student identification.

---

### 5. Agriculture *(Coming in Phase 3)*
**Folder:** `agriculture/`

Smallholder and commercial farming data. Exercises: crop yield analysis, seasonal trends, market price tracking.

---

### 6. E-commerce *(Coming in Phase 3)*
**Folder:** `ecommerce/`

Online retail platform data. Exercises: cart abandonment, campaign ROI, product recommendation logic.

---

### 7. Transport / Logistics *(Coming in Phase 3)*
**Folder:** `transport/`

Bus and freight company data. Exercises: route analysis, driver performance, on-time delivery tracking.

---

### 8. HR System *(Coming in Phase 3)*
**Folder:** `hr/`

Company human resources data. Exercises: turnover analysis, performance reviews, compensation bands.

---

### 9. Public Health *(Coming in Phase 3)*
**Folder:** `public_health/`

District health office data. Exercises: disease outbreak tracking, vaccination coverage, mortality rates.

---

## How to Load the Datasets

### PostgreSQL

```bash
# Create the database first
createdb sql_made_simple

# Load a dataset
psql sql_made_simple < datasets/retail_store/create_tables_postgres.sql
psql sql_made_simple < datasets/retail_store/insert_data_postgres.sql

# Load hospital dataset
psql sql_made_simple < datasets/hospital/create_tables_postgres.sql
psql sql_made_simple < datasets/hospital/insert_data_postgres.sql

# Load banking dataset
psql sql_made_simple < datasets/banking/create_tables_postgres.sql
psql sql_made_simple < datasets/banking/insert_data_postgres.sql
```

### SQLite (no server needed)

```bash
# Retail store
sqlite3 retail.db < datasets/retail_store/create_tables_sqlite.sql
sqlite3 retail.db < datasets/retail_store/insert_data_sqlite.sql

# Then open with:
sqlite3 retail.db
sqlite> .tables
sqlite> SELECT * FROM customers LIMIT 5;
```

### Docker (everything at once)

```bash
docker-compose up -d
# PostgreSQL on localhost:5432 (user: paul, password: learnSQL2024)
# pgAdmin on http://localhost:5050 (email: paul@sqlmadesimple.com)
```

---

## Currency Reference

All monetary values in the retail and banking datasets use **UGX (Ugandan Shilling)**.

| Amount in UGX | Approximate USD |
|---|---|
| 1,000 | $0.27 |
| 10,000 | $2.70 |
| 50,000 | $13.50 |
| 100,000 | $27.00 |
| 1,000,000 | $270.00 |
| 10,000,000 | $2,700.00 |

Hospital fees in Kenya-based scenarios use **KES (Kenyan Shillings)**. Banking data uses both UGX and KES depending on branch country.
