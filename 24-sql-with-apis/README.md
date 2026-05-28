# Chapter 24 — SQL with APIs

> *"An API is how your SQL database talks to the world. Every mobile app, every website, every integration — they all talk to a database through an API."*

---

## What You Will Learn
- How APIs use databases
- Building a REST API with FastAPI and PostgreSQL
- Reading data (GET endpoints)
- Writing data (POST, PUT, DELETE endpoints)
- Filtering and pagination through the API
- Using SQLAlchemy with FastAPI

---

## Setup

```bash
pip install fastapi uvicorn psycopg2-binary sqlalchemy python-dotenv
```

```
project/
├── main.py          ← FastAPI app
├── database.py      ← Database connection
├── models.py        ← SQLAlchemy models
├── schemas.py       ← Pydantic request/response schemas
└── .env             ← Database credentials (do NOT commit this)
```

---

## database.py — Connection Setup

```python
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, declarative_base
import os

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://paul:password@localhost/sql_made_simple")

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
```

---

## models.py — Database Tables as Python Classes

```python
from sqlalchemy import Column, Integer, String, Numeric, Boolean, Date, DateTime, ForeignKey, func
from database import Base

class Customer(Base):
    __tablename__ = "customers"

    customer_id    = Column(Integer, primary_key=True, index=True)
    first_name     = Column(String(100), nullable=False)
    last_name      = Column(String(100), nullable=False)
    email          = Column(String(200), unique=True, nullable=False)
    country        = Column(String(100))
    city           = Column(String(100))
    loyalty_points = Column(Integer, default=0)
    is_active      = Column(Boolean, default=True)
    created_at     = Column(DateTime, server_default=func.now())

class Order(Base):
    __tablename__ = "orders"

    order_id      = Column(Integer, primary_key=True, index=True)
    customer_id   = Column(Integer, ForeignKey("customers.customer_id"))
    total_amount  = Column(Numeric(12, 2))
    status        = Column(String(30), default="pending")
    order_date    = Column(Date)
    payment_method = Column(String(50))
```

---

## schemas.py — Request and Response Shapes

```python
from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import date, datetime
from decimal import Decimal

class CustomerCreate(BaseModel):
    first_name: str
    last_name: str
    email: EmailStr
    country: Optional[str] = None
    city: Optional[str] = None

class CustomerResponse(BaseModel):
    customer_id:    int
    first_name:     str
    last_name:      str
    email:          str
    country:        Optional[str]
    city:           Optional[str]
    loyalty_points: int
    created_at:     datetime

    class Config:
        from_attributes = True  # allows reading from SQLAlchemy model

class OrderResponse(BaseModel):
    order_id:       int
    customer_id:    int
    total_amount:   Decimal
    status:         str
    order_date:     date
    payment_method: Optional[str]

    class Config:
        from_attributes = True
```

---

## main.py — The API

```python
from fastapi import FastAPI, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from sqlalchemy import text
from typing import List, Optional
import models, schemas
from database import engine, get_db

models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="Retail Store API")

# ─── Customers ────────────────────────────────────────────────

@app.get("/customers", response_model=List[schemas.CustomerResponse])
def list_customers(
    country: Optional[str] = Query(None, description="Filter by country"),
    limit: int = Query(20, le=100),
    offset: int = 0,
    db: Session = Depends(get_db)
):
    """Get all customers, optionally filtered by country."""
    query = db.query(models.Customer).filter(models.Customer.is_active == True)
    if country:
        query = query.filter(models.Customer.country == country)
    return query.offset(offset).limit(limit).all()


@app.get("/customers/{customer_id}", response_model=schemas.CustomerResponse)
def get_customer(customer_id: int, db: Session = Depends(get_db)):
    """Get a single customer by ID."""
    customer = db.query(models.Customer).filter(
        models.Customer.customer_id == customer_id
    ).first()
    if not customer:
        raise HTTPException(status_code=404, detail="Customer not found")
    return customer


@app.post("/customers", response_model=schemas.CustomerResponse, status_code=201)
def create_customer(customer: schemas.CustomerCreate, db: Session = Depends(get_db)):
    """Create a new customer."""
    # Check for duplicate email
    existing = db.query(models.Customer).filter(
        models.Customer.email == customer.email
    ).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")

    db_customer = models.Customer(**customer.dict())
    db.add(db_customer)
    db.commit()
    db.refresh(db_customer)
    return db_customer


@app.put("/customers/{customer_id}", response_model=schemas.CustomerResponse)
def update_customer(
    customer_id: int,
    customer: schemas.CustomerCreate,
    db: Session = Depends(get_db)
):
    """Update a customer."""
    db_customer = db.query(models.Customer).filter(
        models.Customer.customer_id == customer_id
    ).first()
    if not db_customer:
        raise HTTPException(status_code=404, detail="Customer not found")

    for key, value in customer.dict().items():
        setattr(db_customer, key, value)

    db.commit()
    db.refresh(db_customer)
    return db_customer


@app.delete("/customers/{customer_id}", status_code=204)
def delete_customer(customer_id: int, db: Session = Depends(get_db)):
    """Soft-delete a customer (mark as inactive)."""
    db_customer = db.query(models.Customer).filter(
        models.Customer.customer_id == customer_id
    ).first()
    if not db_customer:
        raise HTTPException(status_code=404, detail="Customer not found")

    db_customer.is_active = False
    db.commit()


# ─── Orders ───────────────────────────────────────────────────

@app.get("/customers/{customer_id}/orders", response_model=List[schemas.OrderResponse])
def get_customer_orders(
    customer_id: int,
    status: Optional[str] = None,
    db: Session = Depends(get_db)
):
    """Get all orders for a customer."""
    query = db.query(models.Order).filter(models.Order.customer_id == customer_id)
    if status:
        query = query.filter(models.Order.status == status)
    return query.order_by(models.Order.order_date.desc()).all()


# ─── Analytics ────────────────────────────────────────────────

@app.get("/analytics/revenue-by-country")
def revenue_by_country(db: Session = Depends(get_db)):
    """Revenue totals per country."""
    result = db.execute(text("""
        SELECT c.country, SUM(o.total_amount) AS revenue, COUNT(o.order_id) AS orders
        FROM orders o
        JOIN customers c ON o.customer_id = c.customer_id
        WHERE o.status = 'completed'
        GROUP BY c.country
        ORDER BY revenue DESC
    """))
    return [dict(row._mapping) for row in result]
```

---

## Running the API

```bash
uvicorn main:app --reload

# Visit the auto-generated docs:
# http://localhost:8000/docs       ← interactive Swagger UI
# http://localhost:8000/redoc      ← clean ReDoc documentation
```

---

## Testing the API

```bash
# List customers
curl http://localhost:8000/customers

# Filter by country
curl "http://localhost:8000/customers?country=Uganda&limit=5"

# Get one customer
curl http://localhost:8000/customers/1

# Create a customer
curl -X POST http://localhost:8000/customers \
  -H "Content-Type: application/json" \
  -d '{"first_name": "Amina", "last_name": "Nalwanga", "email": "amina@test.com", "country": "Uganda"}'

# Update a customer
curl -X PUT http://localhost:8000/customers/1 \
  -H "Content-Type: application/json" \
  -d '{"first_name": "Amina", "last_name": "Nalwanga", "email": "amina@test.com", "city": "Entebbe"}'

# Delete a customer
curl -X DELETE http://localhost:8000/customers/1
```

---

## Practice Exercises

1. Add a `GET /products` endpoint that returns all active products, with optional filtering by `category_id`.
2. Add a `POST /orders` endpoint that creates a new order for an existing customer. Validate that the customer exists.
3. Add a `GET /analytics/top-products` endpoint that returns the top 10 best-selling products (by quantity sold) from the `order_items` table.
4. Add pagination (limit and offset) to the orders endpoint.

---

## Next: [Chapter 25 — SQL for BI and Dashboards](../25-sql-for-bi-dashboards/README.md)
