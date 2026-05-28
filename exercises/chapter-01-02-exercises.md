# Exercises — Chapters 01 & 02
## Database Fundamentals + Basic SQL

> **How to use these exercises:**
> 1. Set up the retail store dataset first (see `datasets/retail_store/`)
> 2. Try each exercise on your own before looking at solutions
> 3. Solutions are in `solutions/chapter-01-02-solutions.sql`
> 4. It's okay to get stuck! That's how learning happens.

---

## Section A — Beginner (No prior SQL needed)

### Exercise A1: Your First SELECT
Write a query to see all columns and all rows from the `customers` table.

### Exercise A2: Specific Columns
Write a query to see only the `first_name`, `last_name`, and `country` of all customers.

### Exercise A3: Count Rows
How many customers are in the database? Write a query using `COUNT(*)`.

### Exercise A4: Distinct Values
What unique countries do our customers come from? Use `SELECT DISTINCT`.

### Exercise A5: Sorting
Show all customers sorted by `last_name` from A to Z.

### Exercise A6: Sorting Descending
Show all products sorted by `unit_price` from most expensive to least expensive. Show only `product_name` and `unit_price`.

### Exercise A7: Limit Results
Show only the first 5 customers from the table.

### Exercise A8: Filter by Country
Show only customers from Uganda.

### Exercise A9: Filter by Price
Show all products that cost more than 10,000 UGX. Show `product_name` and `unit_price`.

### Exercise A10: Find NULL Values
Which customers are missing an email address? (Where email IS NULL)

---

## Section B — Intermediate (After reading Chapter 02)

### Exercise B1: Multiple Conditions
Find all customers who are from Uganda AND have more than 2,000 loyalty points.

### Exercise B2: OR Condition
Find all customers from Kenya OR Ghana.

### Exercise B3: BETWEEN
Find all products with a price BETWEEN 5,000 and 20,000 UGX.

### Exercise B4: LIKE — Pattern Matching
Find all products whose name contains the word "Oil".

### Exercise B5: IN Operator
Find all customers from these countries: Uganda, Kenya, Ghana.
Use the `IN` operator.

### Exercise B6: Aliases
Write a query that shows customer's full name (combine first_name and last_name) with an alias called `full_name`, and their country. Use PostgreSQL string concatenation: `first_name || ' ' || last_name`.

### Exercise B7: INSERT
Insert yourself as a new customer into the `customers` table. Use your real name, a fake email, and your city and country.

### Exercise B8: UPDATE
Update your loyalty_points to 1000 for the customer you just inserted.

### Exercise B9: DELETE
Delete the customer record you just inserted. Be careful to use WHERE!

### Exercise B10: Create a Table
Create a new table called `suppliers` with these columns:
- supplier_id (primary key, auto-increment)
- supplier_name (text, required)
- country (text)
- phone (text)
- email (text)
- is_active (boolean, default true)

---

## Section C — Challenge Questions

### Exercise C1: Profit Margin
Calculate the profit margin for each product as a percentage:
`profit_margin = ((unit_price - cost_price) / unit_price) * 100`

Show `product_name`, `unit_price`, `cost_price`, and `profit_margin` rounded to 2 decimal places.
Sort by profit_margin from highest to lowest.

### Exercise C2: Stock Value
Calculate the total value of all inventory currently in stock:
`stock_value = stock_quantity * cost_price`

Show the grand total across all products as a single number.

### Exercise C3: Products Per Category
Show each category name and how many products it contains.
Sort by product count from highest to lowest.

### Exercise C4: Low Stock Alert
Find all products where `stock_quantity` is below 100. This would be a "low stock" alert.
Show product_name, stock_quantity, and supplier.
Sort by stock_quantity ascending (most urgent first).

### Exercise C5: Design Challenge
You are building a database for a hospital. 
Think about what tables you would need and what columns each table would have.

Write the CREATE TABLE statements for:
- patients
- doctors  
- appointments

Consider: What is the primary key for each? What are the foreign keys? What data types make sense for each column?

---

## Bonus: Real Business Scenario

**Scenario:** You are the data analyst at Sentongo Mart. The CEO asks you three questions:

1. "How many customers do we have in each country?"
2. "What are our 5 most expensive products?"
3. "How many products do we have per category, and what is the average price per category?"

Write SQL queries to answer each question.

---

*Solutions → [solutions/chapter-01-02-solutions.sql](../solutions/chapter-01-02-solutions.sql)*
