# Exercises — Chapters 03 to 08

**SQL Made Simple — Paul Sentongo**
**Dataset:** Retail Store (Sentongo Mart) — see `datasets/retail_store/`

---

## Chapter 03: Filtering & Sorting

### Beginner
1. Find all products with a unit price between UGX 5,000 and 15,000.
2. List all customers from Uganda, sorted alphabetically by last name.
3. Find all orders placed using mobile money in November 2024.

### Intermediate
4. Find all products whose name contains "Oil" OR "Flour", sorted by price descending.
5. Find all customers whose loyalty_points are NOT between 1,000 and 4,000, and who are NOT from Uganda.
6. Show the 5 most recently created customer accounts.

### Challenge
7. Find all orders where the discount is more than 10% of the total amount.
8. List all products that are available (is_available = true) but have fewer than 200 units in stock, sorted by stock quantity ascending.

---

## Chapter 04: Aggregation & Grouping

### Beginner
1. How many customers are there total? How many have a loyalty_points value above 2,000?
2. What is the total revenue, average order value, and highest single order value?
3. How many products are in each category?

### Intermediate
4. What is the total revenue and average order value for each store? Show the store name.
5. Which payment methods have been used more than 10 times? Show the method, count, and total revenue.
6. Find all product categories where the average product price is above UGX 10,000.

### Challenge
7. What percentage of total orders was placed by each store? Show store name and percentage.
8. Find the month with the highest total revenue. Show the month name, order count, and revenue.

---

## Chapter 05: Joins Made Simple

### Beginner
1. List all products with their category names. Include the category description.
2. Show all orders with the customer's full name and country.
3. Show each store with the number of employees working there.

### Intermediate
4. List the top 10 orders by value, showing: customer name, store name, order date, and total amount.
5. For each category, show the total revenue generated (sum of order_items subtotals for products in that category).
6. Find all customers who have purchased from more than one store.

### Challenge
7. Show each employee with the total value of orders they have processed. Only include active employees.
8. For each customer, show their first order date, most recent order date, total orders, and total spend. Use appropriate JOINs.

---

## Chapter 06: Subqueries & CTEs

### Beginner
1. Using a subquery, find all products that have been ordered at least once.
2. Using NOT IN, find customers who have never placed an order.
3. Write a query to find any products more expensive than Pringles Original.

### Intermediate
4. Using a CTE, calculate each customer's total spend and categorise them: VIP (>500K), Gold (>200K), Silver (>50K), Standard (others).
5. Using a subquery in FROM, find the average order value per store and then show stores above the overall average.
6. Using EXISTS, find all employees who have processed at least one order over UGX 100,000.

### Challenge
7. Using multiple CTEs, produce a report showing: customer name, their total orders, total spend, average order value, and their ranking by spend.
8. Find products that are in the top 3 by revenue within their category. Use a CTE and ROW_NUMBER or RANK.

---

## Chapter 07: Window Functions

### Beginner
1. Assign a row number to each order sorted by date (oldest first).
2. For each product, show its price and its rank within its category by price (most expensive = rank 1).
3. Show each order's total amount alongside the store's average order value.

### Intermediate
4. Calculate a running total of revenue across all orders, ordered by date.
5. For each store, rank orders by value (highest first). Show the top 2 orders per store.
6. Show each order with the previous order's amount for the same customer (using LAG).

### Challenge
7. Build a full month-over-month revenue table with: month, revenue, previous month's revenue, absolute change, and percentage change.
8. Divide customers into 4 quartiles by lifetime spend. Show the average spend and customer count per quartile.

---

## Chapter 08: Data Cleaning

### Beginner
1. Count the number of NULL values in each important column of the customers table.
2. Write a SELECT that shows all customers, replacing NULL emails with 'Not Provided'.
3. Find any products where cost_price is NULL or greater than unit_price (impossible margin).

### Intermediate
4. Find all duplicate products (same product_name exists more than once).
5. Write an UPDATE to standardise the payment_method column — make all values lowercase and trim spaces.
6. Find any orders where the status column contains unexpected values (not 'completed', 'pending', or 'cancelled').

### Challenge
7. Build a complete data quality dashboard query that returns: table name, total rows, and counts of NULL values for key columns.
8. Identify the 3 orders with the most extreme total_amount values relative to their store's average (highest absolute Z-score).

---

## Solutions

All solutions are in the `/solutions/` directory:
- `solutions/chapter-03-04-05-solutions.sql`
- `solutions/chapter-06-07-08-solutions.sql`

**Tip:** Try each exercise yourself first. Only check the solutions if you are stuck for more than 20 minutes — that's when reading a solution actually teaches you something.
