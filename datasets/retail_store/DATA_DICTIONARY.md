# Retail Store Dataset — Data Dictionary

**Dataset:** Sentongo Mart (fictional East African retail chain)  
**Domain:** Retail / Consumer Goods  
**Tables:** 6  
**Estimated rows:** ~5,000 (with full data generation)  
**Author:** Paul Sentongo

---

## Overview

This dataset models a small chain of retail supermarkets across Uganda. It is the primary training dataset for Chapters 00–09 and is used in the beginner and intermediate project tracks.

**Business Context:**  
Sentongo Mart has 5 stores across Uganda. They sell groceries, household goods, beverages, and personal care products. Management wants to understand sales trends, top products, customer loyalty, and store performance.

---

## Tables

### `stores`
Physical store locations.

| Column | Type | Description | Example |
|---|---|---|---|
| store_id | SERIAL (PK) | Unique store identifier | 1 |
| store_name | VARCHAR(200) | Full name of the store | 'Sentongo Mart - Kampala Central' |
| city | VARCHAR(100) | City where the store is located | 'Kampala' |
| country | VARCHAR(100) | Country | 'Uganda' |
| phone | VARCHAR(20) | Store phone number | '+256-41-4230000' |
| opened_date | DATE | When the store first opened | '2018-03-01' |

---

### `employees`
Store staff members.

| Column | Type | Description | Example |
|---|---|---|---|
| employee_id | SERIAL (PK) | Unique employee identifier | 1 |
| first_name | VARCHAR(100) | First name | 'Daniel' |
| last_name | VARCHAR(100) | Last name | 'Mugisha' |
| role | VARCHAR(100) | Job title | 'Store Manager' |
| store_id | INT (FK → stores) | Which store they work in | 1 |
| hire_date | DATE | Date they were hired | '2018-03-01' |
| salary | DECIMAL(12,2) | Monthly salary in UGX | 3500000.00 |
| is_active | BOOLEAN | Still employed? | TRUE |

---

### `customers`
People who shop at the stores.

| Column | Type | Description | Example |
|---|---|---|---|
| customer_id | SERIAL (PK) | Unique customer identifier | 1 |
| first_name | VARCHAR(100) | First name | 'Amina' |
| last_name | VARCHAR(100) | Last name | 'Nalwanga' |
| email | VARCHAR(200) | Email address (unique) | 'amina.n@email.com' |
| phone | VARCHAR(20) | Phone number | '+256701234001' |
| city | VARCHAR(100) | City of residence | 'Kampala' |
| country | VARCHAR(100) | Country of residence | 'Uganda' |
| date_of_birth | DATE | Customer's birthdate | '1990-03-15' |
| loyalty_points | INTEGER | Accumulated loyalty points | 4200 |
| created_at | TIMESTAMP | When the account was created | '2024-06-01 09:00:00' |

---

### `categories`
Product groupings.

| Column | Type | Description | Example |
|---|---|---|---|
| category_id | SERIAL (PK) | Unique category identifier | 1 |
| category_name | VARCHAR(150) | Name of the category | 'Grains & Flour' |
| description | TEXT | What the category includes | 'Maize flour, rice, wheat...' |

**Categories in this dataset:**
- Grains & Flour
- Beverages
- Dairy & Eggs
- Cooking Essentials
- Personal Care
- Household
- Fresh Produce
- Meat & Fish
- Snacks
- Baby Products

---

### `products`
Items sold in the stores.

| Column | Type | Description | Example |
|---|---|---|---|
| product_id | SERIAL (PK) | Unique product identifier | 1 |
| product_name | VARCHAR(200) | Full product name | 'Unga Pembe Maize Flour 2kg' |
| category_id | INT (FK → categories) | Product category | 1 |
| unit_price | DECIMAL(10,2) | Selling price in UGX | 8500.00 |
| cost_price | DECIMAL(10,2) | What the store paid for it | 6200.00 |
| stock_quantity | INTEGER | Current units in stock | 320 |
| unit | VARCHAR(50) | Unit of measure | 'pack', 'bottle', 'kg' |
| supplier | VARCHAR(200) | Product supplier | 'Pembe Flour Mills' |
| is_available | BOOLEAN | Is it currently for sale? | TRUE |

---

### `orders`
Purchase transactions. One row per customer checkout.

| Column | Type | Description | Example |
|---|---|---|---|
| order_id | SERIAL (PK) | Unique order identifier | 1 |
| customer_id | INT (FK → customers) | Who placed the order | 1 |
| employee_id | INT (FK → employees) | Who processed the order | 2 |
| store_id | INT (FK → stores) | Which store | 1 |
| order_date | TIMESTAMP | When the order was placed | '2024-06-03 09:15:00' |
| payment_method | VARCHAR(50) | How they paid | 'mobile_money' |
| total_amount | DECIMAL(12,2) | Total before discount | 45500.00 |
| discount_amount | DECIMAL(10,2) | Discount applied | 0.00 |
| status | VARCHAR(50) | Order status | 'completed' |

**Payment methods:** cash, mobile_money, card  
**Order statuses:** pending, completed, cancelled

---

### `order_items`
Individual products within an order. One row per product per order.

| Column | Type | Description | Example |
|---|---|---|---|
| item_id | SERIAL (PK) | Unique item identifier | 1 |
| order_id | INT (FK → orders) | Which order | 1 |
| product_id | INT (FK → products) | Which product | 1 |
| quantity | INTEGER | How many units | 2 |
| unit_price | DECIMAL(10,2) | Price at time of sale | 8500.00 |
| subtotal | DECIMAL(12,2) | quantity × unit_price (computed) | 17000.00 |

---

## ER Diagram

```
stores ──< employees
  │
  └──< orders >── customers
          │
          └──< order_items >── products >── categories
```

Full Mermaid diagram in: `diagrams/er_diagrams/retail_store_er.md`

---

## Business Questions to Explore

### Beginner
1. How many customers do we have?
2. Which products are currently out of stock (stock_quantity = 0)?
3. How many orders were placed in each month?
4. What are all the product categories?
5. Which customers are from Uganda?

### Intermediate
6. What is the total revenue by store?
7. Who are the top 5 customers by total spending?
8. Which products have the highest profit margin?
9. What is the average order value by payment method?
10. Which month had the highest revenue?
11. How many orders does each customer place on average?
12. Which categories generate the most revenue?

### Advanced
13. What is each customer's lifetime value (total spent since joining)?
14. What is the month-over-month revenue growth?
15. Which customers have not made a purchase in the last 60 days?
16. What is the running total of revenue across all orders?
17. Rank products by revenue within each category
18. Which products are frequently bought together?
19. Identify customers who have decreased their spending over time

---

## Known Data Quality Issues (for Chapter 08 — Data Cleaning)

1. Some orders have `total_amount` that doesn't match the sum of `order_items.subtotal` (intentional discrepancy for cleaning practice)
2. Phone numbers have mixed formats (`+256...` vs `0701...`)
3. Some customers are missing email addresses
4. A few products have `cost_price` NULL (missing supplier data)
5. Dates are consistent but some timestamps use different timezones

---

## Loading the Dataset

```bash
# PostgreSQL
psql your_database < create_tables_postgres.sql
psql your_database < insert_data_postgres.sql

# SQLite
sqlite3 retail.db < create_tables_sqlite.sql
sqlite3 retail.db < insert_data_sqlite.sql

# Verify
psql your_database -c "SELECT COUNT(*) FROM orders;"
```
