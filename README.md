# SQL Made Simple — Complete Course by Paul Sentongo

A free, complete SQL course from absolute beginner to advanced. Built for anyone who wants to actually understand SQL, not just copy-paste queries.

Every chapter teaches one concept at a time, uses real datasets with real-world scenarios, and shows you the exact code you need.

---

## Who this is for

You do not need any experience. If you know how to open a spreadsheet, you can follow this course.

| You are                             | Start here                     |
| ----------------------------------- | ------------------------------ |
| Complete beginner                   | Chapter 00 — Getting Started  |
| Know SELECT but not much else       | Chapter 02 — Basic SQL        |
| Comfortable with basics, want JOINs | Chapter 05 — Joins            |
| Know JOINs, want analytics SQL      | Chapter 07 — Window Functions |
| Experienced, want performance       | Chapter 14 — Indexes          |
| Looking for interview prep          | Chapter 29 — Interview Prep   |

---

## How to use this course

Each chapter is a folder with a README that teaches the concept step by step. Open the README, read it, and run the queries yourself. The datasets are in the `datasets/` folder.

You do not need to go in order. Earlier chapters build on each other, but from Chapter 06 onward you can jump to what you need.

---

## Setup

**Browser — no installation**

Go to [sqliteonline.com](https://sqliteonline.com) or [db-fiddle.com](https://www.db-fiddle.com). Paste the dataset SQL and start running queries immediately.

**SQLite — easiest local option**

```bash
git clone https://github.com/paulsentongo/sql-made-simple.git
cd sql-made-simple

sqlite3 retail.db < datasets/retail_store/create_tables_sqlite.sql
sqlite3 retail.db < datasets/retail_store/insert_data_sqlite.sql
sqlite3 retail.db
```

**PostgreSQL — recommended for serious learning**

```bash
createdb sql_made_simple
psql sql_made_simple < datasets/retail_store/create_tables_postgres.sql
psql sql_made_simple < datasets/retail_store/insert_data_postgres.sql
psql sql_made_simple
```

**Docker — full environment with pgAdmin**

```bash
docker-compose up -d
# PostgreSQL at localhost:5432
# pgAdmin at http://localhost:5050
```

---

## Chapters

### Beginner

| Chapter                      | Topic                    | What you learn                                                |
| ---------------------------- | ------------------------ | ------------------------------------------------------------- |
| [00](00-getting-started/)       | Getting Started          | What SQL is, how to set up, your first query                  |
| [01](01-database-fundamentals/) | Database Fundamentals    | Tables, rows, columns, primary keys, foreign keys, data types |
| [02](02-basic-sql/)             | Basic SQL                | SELECT, INSERT, UPDATE, DELETE                                |
| [03](03-filtering-sorting/)     | Filtering and Sorting    | WHERE, AND, OR, LIKE, IN, BETWEEN, ORDER BY, LIMIT            |
| [04](04-aggregation-grouping/)  | Aggregation and Grouping | COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING                   |

### Intermediate

| Chapter                       | Topic               | What you learn                                                |
| ----------------------------- | ------------------- | ------------------------------------------------------------- |
| [05](05-joins-made-simple/)      | Joins               | INNER, LEFT, RIGHT, FULL OUTER, SELF, CROSS JOIN              |
| [06](06-subqueries-ctes/)        | Subqueries and CTEs | Nested queries, WITH clause, correlated subqueries, recursion |
| [07](07-window-functions/)       | Window Functions    | ROW_NUMBER, RANK, LAG, LEAD, running totals, moving averages  |
| [08](08-data-cleaning-with-sql/) | Data Cleaning       | NULL handling, deduplication, string fixing, validation       |
| [09](09-sql-for-analytics/)      | SQL for Analytics   | Business KPIs, cohort analysis, funnel queries                |

### Applied

| Chapter                         | Topic            | What you learn                                         |
| ------------------------------- | ---------------- | ------------------------------------------------------ |
| [10](10-sql-for-data-engineering/) | Data Engineering | ETL pipelines, staging tables, data warehouse patterns |
| [11](11-sql-for-web-applications/) | Web Applications | CRUD, user sessions, migrations                        |
| [12](12-database-design/)          | Database Design  | Schema design, ER diagrams, choosing relationships     |
| [13](13-normalization/)            | Normalization    | 1NF, 2NF, 3NF, BCNF, and when to denormalize           |

### Performance

| Chapter                    | Topic                 | What you learn                                         |
| -------------------------- | --------------------- | ------------------------------------------------------ |
| [14](14-indexes-performance/) | Indexes               | B-tree, composite, covering indexes, when indexes help |
| [15](15-query-optimization/)  | Query Optimization    | EXPLAIN ANALYZE, slow query patterns, rewrites         |
| [16](16-memory-optimization/) | Memory and Efficiency | Pagination, streaming, avoiding memory spills          |

### Advanced Features

| Chapter                            | Topic                 | What you learn                                                  |
| ---------------------------------- | --------------------- | --------------------------------------------------------------- |
| [17](17-transactions-acid/)           | Transactions and ACID | BEGIN, COMMIT, ROLLBACK, isolation levels, deadlocks            |
| [18](18-stored-procedures-functions/) | Stored Procedures     | Functions, procedures, triggers                                 |
| [19](19-views-materialized-views/)    | Views                 | Simple views, materialized views, refresh strategies            |
| [20](20-partitioning-sharding/)       | Partitioning          | Range, list, hash partitioning; sharding concepts               |
| [21](21-security-permissions/)        | Security              | GRANT, REVOKE, roles, row-level security, SQL injection defense |

### SQL with Python

| Chapter                | Topic           | What you learn                                |
| ---------------------- | --------------- | --------------------------------------------- |
| [22](22-sql-with-python/) | SQL with Python | sqlite3, psycopg2, SQLAlchemy                 |
| [23](23-sql-with-pandas/) | SQL with Pandas | read_sql, to_sql, mixing pandas and SQL       |
| [24](24-sql-with-apis/)   | SQL with APIs   | FastAPI + PostgreSQL, building REST endpoints |

### Dialects and Cloud

| Chapter                            | Topic             | What you learn                                        |
| ---------------------------------- | ----------------- | ----------------------------------------------------- |
| [25](25-sql-for-bi-dashboards/)       | BI and Dashboards | Reporting queries, pivot tables, dashboard SQL        |
| [26](26-sql-variants-comparison/)     | SQL Variants      | PostgreSQL vs MySQL vs SQLite vs BigQuery differences |
| [27](27-database-engines-comparison/) | Database Engines  | Relational vs NoSQL vs columnar — when to use what   |
| [28](28-cloud-databases/)             | Cloud Databases   | BigQuery, Snowflake, Redshift, Aurora                 |

### Career

| Chapter                      | Topic             | What you learn                                       |
| ---------------------------- | ----------------- | ---------------------------------------------------- |
| [29](29-interview-preparation/) | Interview Prep    | 100+ questions with answers, patterns companies test |
| [30](30-capstone-projects/)     | Capstone Projects | Five end-to-end projects for your portfolio          |

---

## Datasets

All datasets come with table creation scripts (PostgreSQL and SQLite), sample data, and a data dictionary.

| Dataset                             | Domain     | What it contains                               |
| ----------------------------------- | ---------- | ---------------------------------------------- |
| [Retail Store](datasets/retail_store/) | Commerce   | Customers, products, orders, stores, employees |
| [Hospital](datasets/hospital/)         | Healthcare | Patients, doctors, appointments, diagnoses     |
| [Banking](datasets/banking/)           | Finance    | Accounts, customers, transactions              |

The retail store dataset is used throughout the beginner and intermediate chapters.

---

## Reference materials

- [Beginner Cheat Sheet](cheat-sheets/beginner-cheat-sheet.md)
- [Intermediate Cheat Sheet](cheat-sheets/intermediate-cheat-sheet.md)
- [PDF: SQL Beginner Cheat Sheet](assets/sql-beginner-cheat-sheet.pdf)
- [PDF: SQL Intermediate Cheat Sheet](assets/sql-intermediate-cheat-sheet.pdf)
- [PDF: SQL Joins Visual Guide](assets/sql-joins-visual-guide.pdf)
- [PDF: SQL Interview Prep](assets/sql-interview-prep.pdf)
- [PDF: SQL Made Simple Guide](assets/sql-made-simple-guide.pdf)

---

## Exercises and solutions

Practice problems are in [exercises/](exercises/). Solutions are in [solutions/](solutions/). Try the exercises before reading the solutions.

---

## Repository structure

```
sql-made-simple/
├── 00-getting-started/
├── 01-database-fundamentals/
├── ... (chapters 02-30)
│
├── datasets/
│   ├── retail_store/       ← Main teaching dataset
│   ├── hospital/
│   └── banking/
│
├── cheat-sheets/           ← Quick reference
├── exercises/              ← Practice problems
├── solutions/              ← Exercise answers
├── projects/               ← Standalone projects
├── python-integration/     ← SQL + Python examples
├── diagrams/               ← ER diagrams and join visuals
└── assets/                 ← PDF cheat sheets
```

---

## Suggested path

**Week 1-2:** Chapters 00-04 (basics, filtering, aggregation)
**Week 3-4:** Chapters 05-08 (joins, CTEs, window functions, data cleaning)
**Week 5-6:** Chapters 09-13 (analytics, design, normalization)
**Week 7-8:** Chapters 14-17 (performance, transactions)
**Week 9+:** Chapters 18-30 based on your specific goals

---

## License

MIT. Use anything here freely for learning, teaching, or building.

---

## Author

Paul Sentongo — Data Scientist.

GitHub: https://github.com/sentongo-web/
