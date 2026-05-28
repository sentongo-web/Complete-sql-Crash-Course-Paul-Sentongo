# Retail Store ER Diagram

This diagram shows all the tables in the Retail Store dataset and how they connect to each other.

---

## Entity-Relationship Diagram

```mermaid
erDiagram
    STORES {
        int store_id PK
        varchar store_name
        varchar city
        varchar country
        varchar phone
        date opened_date
    }

    EMPLOYEES {
        int employee_id PK
        varchar first_name
        varchar last_name
        varchar role
        int store_id FK
        date hire_date
        decimal salary
        boolean is_active
    }

    CUSTOMERS {
        int customer_id PK
        varchar first_name
        varchar last_name
        varchar email
        varchar phone
        varchar city
        varchar country
        date date_of_birth
        int loyalty_points
        timestamp created_at
    }

    CATEGORIES {
        int category_id PK
        varchar category_name
        text description
    }

    PRODUCTS {
        int product_id PK
        varchar product_name
        int category_id FK
        decimal unit_price
        decimal cost_price
        int stock_quantity
        varchar unit
        varchar supplier
        boolean is_available
    }

    ORDERS {
        int order_id PK
        int customer_id FK
        int employee_id FK
        int store_id FK
        timestamp order_date
        varchar payment_method
        decimal total_amount
        decimal discount_amount
        varchar status
    }

    ORDER_ITEMS {
        int item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal unit_price
        decimal subtotal
    }

    STORES ||--o{ EMPLOYEES : "employs"
    STORES ||--o{ ORDERS : "processes"
    CUSTOMERS ||--o{ ORDERS : "places"
    EMPLOYEES ||--o{ ORDERS : "handles"
    ORDERS ||--o{ ORDER_ITEMS : "contains"
    PRODUCTS ||--o{ ORDER_ITEMS : "appears in"
    CATEGORIES ||--o{ PRODUCTS : "classifies"
```

---

## Reading the Diagram

| Symbol | Meaning |
|---|---|
| `\|\|` | Exactly one (required) |
| `o{` | Zero or more (optional many) |
| `\|\|--o{` | One-to-many relationship |
| `PK` | Primary Key |
| `FK` | Foreign Key |

---

## Relationships Explained

### STORES → EMPLOYEES (One-to-Many)
One store employs many employees. Each employee works in one store.

### STORES → ORDERS (One-to-Many)
One store processes many orders. Each order happens at one store.

### CUSTOMERS → ORDERS (One-to-Many)
One customer can place many orders. Each order belongs to one customer.

### ORDERS → ORDER_ITEMS (One-to-Many)
One order can contain many items. Each order item belongs to one order.

### PRODUCTS → ORDER_ITEMS (One-to-Many)
One product can appear in many order items. Each order item is one product.

### CATEGORIES → PRODUCTS (One-to-Many)
One category contains many products. Each product belongs to one category.

---

## Simple Visual Summary

```
                    STORES
                   /      \
            EMPLOYEES    ORDERS ── CUSTOMERS
                           |
                       ORDER_ITEMS
                           |
                        PRODUCTS ── CATEGORIES
```

---

## Key Query: Joining Everything Together

```sql
-- See complete order details
SELECT
    s.store_name,
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal
FROM orders o
JOIN stores s       ON o.store_id    = s.store_id
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
ORDER BY o.order_date DESC;
```
