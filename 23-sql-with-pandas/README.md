# Chapter 23 — SQL with Pandas

> *"Pandas and SQL overlap a lot. Knowing both lets you pick the right tool for each job — and move data between them smoothly."*

---

## What You Will Learn
- Reading SQL results into pandas DataFrames
- Writing DataFrames back to the database
- SQL vs pandas — when to use each
- Common SQL operations translated to pandas
- Mixing SQL and pandas in a workflow

---

## Reading SQL into Pandas

```python
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine('postgresql://paul:password@localhost/sql_made_simple')
# SQLite: engine = create_engine('sqlite:///retail.db')

# Read a full table
df_customers = pd.read_sql('SELECT * FROM customers', engine)
print(df_customers.head())
print(df_customers.dtypes)

# Read with a parameterized query
country = 'Uganda'
df_uganda = pd.read_sql(
    "SELECT * FROM customers WHERE country = %(country)s",
    engine,
    params={'country': country}
)

# Read a complex query
df_orders = pd.read_sql("""
    SELECT
        o.order_id,
        o.order_date,
        o.total_amount,
        c.first_name || ' ' || c.last_name AS customer_name,
        c.country
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_date >= '2024-01-01'
    ORDER BY o.order_date DESC
""", engine)

print(df_orders.shape)
print(df_orders.describe())
```

---

## Writing DataFrames to SQL

```python
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine('postgresql://paul:password@localhost/sql_made_simple')

# Create a DataFrame
data = {
    'product_name': ['Ugali Flour 2kg', 'Palm Oil 1L', 'Green Tea 50g'],
    'unit_price':   [8500,              15000,          4500],
    'category_id':  [1,                 4,              2],
    'is_active':    [True,              True,           True]
}
df = pd.DataFrame(data)

# Write to database
df.to_sql(
    name='products',        # table name
    con=engine,
    if_exists='append',     # 'fail', 'replace', or 'append'
    index=False             # don't write the DataFrame index as a column
)

# 'replace' drops the table and recreates it:
df.to_sql('temp_products', engine, if_exists='replace', index=False)

# 'fail' raises an error if the table already exists:
df.to_sql('products', engine, if_exists='fail', index=False)
```

---

## SQL vs Pandas — When to Use Each

| Task | Better in SQL | Better in Pandas |
|---|---|---|
| Filtering rows | WHERE clause | df[df.col > val] |
| Joining two tables | JOIN | merge() |
| Grouping and aggregating | GROUP BY | groupby().agg() |
| Window functions | OVER() | transform(), expanding() |
| String manipulation | VARCHAR functions | .str methods |
| Large datasets (millions of rows) | SQL | SQL |
| Complex Python logic | Not possible | Pandas |
| Visualization | Not possible | Matplotlib, Seaborn |
| Machine learning features | Limited | Pandas + scikit-learn |

**Rule of thumb:** Filter and aggregate in SQL. Transform, model, and visualize in Python.

---

## Common SQL Operations in Pandas

```python
import pandas as pd

# Load data
df = pd.read_sql("SELECT * FROM orders", engine)

# SELECT specific columns → pandas column selection
df[['order_id', 'customer_id', 'total_amount']]

# WHERE → boolean indexing
df[df['total_amount'] > 50000]
df[(df['country'] == 'Uganda') & (df['total_amount'] > 10000)]

# ORDER BY → sort_values
df.sort_values('total_amount', ascending=False)
df.sort_values(['country', 'total_amount'], ascending=[True, False])

# LIMIT → head()
df.head(10)

# COUNT(*) → len() or shape
len(df)
df.shape[0]

# GROUP BY + COUNT → groupby + count
df.groupby('country')['order_id'].count()

# GROUP BY + SUM + AVG
df.groupby('status').agg(
    order_count=('order_id', 'count'),
    total_revenue=('total_amount', 'sum'),
    avg_order=('total_amount', 'mean')
)

# JOIN → merge
df_customers = pd.read_sql("SELECT * FROM customers", engine)
df_orders = pd.read_sql("SELECT * FROM orders", engine)

# INNER JOIN
merged = pd.merge(df_orders, df_customers, on='customer_id', how='inner')

# LEFT JOIN
merged_left = pd.merge(df_customers, df_orders, on='customer_id', how='left')

# DISTINCT
df['country'].unique()
df.drop_duplicates(subset=['customer_id'])

# CASE WHEN → np.select or map
import numpy as np
conditions = [
    df['loyalty_points'] >= 5000,
    df['loyalty_points'] >= 3000,
    df['loyalty_points'] >= 1000
]
choices = ['Platinum', 'Gold', 'Silver']
df['tier'] = np.select(conditions, choices, default='Bronze')
```

---

## A Practical Workflow: Sales Analysis

```python
import pandas as pd
from sqlalchemy import create_engine
import matplotlib.pyplot as plt

engine = create_engine('postgresql://paul:password@localhost/sql_made_simple')

# Step 1: Pull aggregated data from SQL (let the database do the heavy lifting)
df = pd.read_sql("""
    SELECT
        DATE_TRUNC('month', o.order_date)::DATE AS month,
        c.country,
        COUNT(o.order_id) AS order_count,
        SUM(o.total_amount) AS revenue
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.status = 'completed'
      AND o.order_date >= '2024-01-01'
    GROUP BY DATE_TRUNC('month', o.order_date), c.country
    ORDER BY month, revenue DESC
""", engine, parse_dates=['month'])

# Step 2: Further processing in pandas
# Pivot: months as rows, countries as columns, revenue as values
pivot = df.pivot_table(
    values='revenue',
    index='month',
    columns='country',
    aggfunc='sum',
    fill_value=0
)

# Step 3: Visualize
pivot.plot(kind='bar', figsize=(12, 6), title='Monthly Revenue by Country')
plt.xlabel('Month')
plt.ylabel('Revenue (UGX)')
plt.tight_layout()
plt.savefig('revenue_by_country.png')
plt.show()

# Step 4: Save summary back to database
summary = df.groupby('country').agg(
    total_revenue=('revenue', 'sum'),
    total_orders=('order_count', 'sum')
).reset_index()

summary.to_sql('country_revenue_summary', engine, if_exists='replace', index=False)
print("Summary saved to database.")
```

---

## Practice Exercises

1. Load the products table into a pandas DataFrame. Filter to only rows where unit_price > 10,000. Sort by price descending. Print the top 5.
2. Load the orders and customers tables. Merge them on customer_id. Calculate the total revenue per country and print it sorted highest first.
3. Load the order_items table. Use pandas groupby to find the top 10 best-selling products by total quantity sold.
4. Load the monthly orders data from SQL (grouped by month). Plot a line chart of revenue over time using matplotlib.

---

## Next: [Chapter 24 — SQL with APIs](../24-sql-with-apis/README.md)
