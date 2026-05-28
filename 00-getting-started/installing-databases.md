# Installing Databases

> *You cannot learn to swim without water. You cannot learn SQL without a database.*

This guide gives you multiple options — from zero-installation browser tools to full local setups — so you can start learning immediately regardless of your computer.

---

## Option 1 — No Installation (Use Browser) ⭐ Recommended for Beginners

If you are brand new, start here. No installation needed.

### SQLite Online
- **URL:** https://sqliteonline.com/
- **What it is:** Run SQL directly in your browser — nothing to install
- **Best for:** Complete beginners, quick practice
- **Supports:** SQLite syntax

### DB Fiddle
- **URL:** https://www.db-fiddle.com/
- **What it is:** Online SQL playground supporting PostgreSQL, MySQL, SQLite
- **Best for:** Testing queries, sharing examples
- **Supports:** PostgreSQL, MySQL, SQLite (choose from dropdown)

### How to use DB Fiddle:
1. Go to https://www.db-fiddle.com/
2. Select **PostgreSQL 15** from the top-right dropdown
3. Paste this in the left (Schema SQL) box:
   ```sql
   CREATE TABLE customers (
     customer_id INT,
     first_name TEXT,
     last_name TEXT,
     country TEXT
   );
   INSERT INTO customers VALUES
     (1, 'Amina', 'Nalwanga', 'Uganda'),
     (2, 'John', 'Okello', 'Kenya'),
     (3, 'Grace', 'Mensah', 'Ghana');
   ```
4. Paste this in the right (Query SQL) box:
   ```sql
   SELECT * FROM customers;
   ```
5. Click **Run** — you will see your results instantly!

---

## Option 2 — SQLite (Easiest Local Setup)

**SQLite** is a database that lives in a single file on your computer. No server needed. Perfect for learning.

### Install on macOS
```bash
# SQLite is already installed on most Macs
sqlite3 --version

# If not installed:
brew install sqlite
```

### Install on Ubuntu/Debian Linux
```bash
sudo apt update
sudo apt install sqlite3
sqlite3 --version
```

### Install on Windows
1. Go to: https://www.sqlite.org/download.html
2. Under **Precompiled Binaries for Windows**, download `sqlite-tools-win32-x86-*.zip`
3. Extract the zip file to `C:\sqlite\`
4. Add `C:\sqlite` to your system PATH
5. Open Command Prompt and run: `sqlite3 --version`

### Your First SQLite Session
```bash
# Start SQLite with a new database file
sqlite3 my_first_database.db

# You will see the SQLite prompt:
# sqlite>

# Create a table
sqlite> CREATE TABLE fruits (id INTEGER, name TEXT, color TEXT);

# Insert data
sqlite> INSERT INTO fruits VALUES (1, 'Mango', 'Yellow');
sqlite> INSERT INTO fruits VALUES (2, 'Avocado', 'Green');
sqlite> INSERT INTO fruits VALUES (3, 'Watermelon', 'Red');

# Query it
sqlite> SELECT * FROM fruits;
# 1|Mango|Yellow
# 2|Avocado|Green
# 3|Watermelon|Red

# Exit SQLite
sqlite> .quit
```

### DB Browser for SQLite (Graphical Interface)
If you prefer a visual interface over the command line:
- **URL:** https://sqlitebrowser.org/dl/
- Download and install for your OS
- Open any .db file and use a spreadsheet-like interface

---

## Option 3 — PostgreSQL (Recommended for Serious Learning) ⭐⭐

**PostgreSQL** is the most powerful open-source database and the one used most in professional settings. It is what this repository primarily uses.

### Install on macOS
```bash
# Using Homebrew (recommended)
brew install postgresql@15
brew services start postgresql@15

# Verify
psql --version
```

Or download the graphical installer from: https://www.postgresql.org/download/macosx/

### Install on Ubuntu/Debian Linux
```bash
sudo apt update
sudo apt install postgresql postgresql-contrib

# Start PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Verify
psql --version
```

### Install on Windows
1. Go to: https://www.postgresql.org/download/windows/
2. Download the installer for PostgreSQL 15
3. Run the installer — keep all defaults
4. Set a password for the `postgres` user (remember this!)
5. Keep the default port: **5432**
6. Finish installation

### Set Up Your First PostgreSQL Database
```bash
# Connect as the postgres superuser
# macOS/Linux:
psql -U postgres

# Windows (use the pgAdmin GUI or psql from Start Menu)

# Inside psql, create your learning database:
CREATE DATABASE sql_made_simple;

# Connect to it
\c sql_made_simple

# Verify you are connected
SELECT current_database();
```

### pgAdmin 4 — Graphical Interface for PostgreSQL
pgAdmin is the official GUI for PostgreSQL. It lets you browse databases, run queries, and manage tables visually.

- **Download:** https://www.pgadmin.org/download/
- Install and connect to your local PostgreSQL server
- Connection details:
  - Host: localhost
  - Port: 5432
  - Username: postgres
  - Password: (what you set during installation)

---

## Option 4 — MySQL

**MySQL** is the most widely used database in the world (especially for websites). We use it in the web application sections.

### Install on macOS
```bash
brew install mysql
brew services start mysql
mysql --version
```

### Install on Ubuntu/Debian
```bash
sudo apt install mysql-server
sudo systemctl start mysql
mysql --version
```

### Install on Windows
1. Download MySQL Installer: https://dev.mysql.com/downloads/installer/
2. Choose "MySQL Community Server"
3. Follow the installer — note your root password

### MySQL Workbench (GUI)
Download MySQL Workbench for a visual interface: https://www.mysql.com/products/workbench/

---

## Option 5 — Docker (Everything Pre-Configured) ⭐⭐⭐

If you know Docker, this is the best option — it sets up PostgreSQL, MySQL, and pgAdmin all at once with zero manual configuration.

```bash
# Make sure Docker is installed: https://www.docker.com/

# From the root of this repository:
docker-compose up -d

# Check that containers are running
docker ps
```

After a minute, you will have:
- **PostgreSQL** running on port **5432**
- **pgAdmin** web interface at **http://localhost:5050**
- **MySQL** running on port **3306**

Login credentials are in `docker-compose.yml`.

---

## Which Should You Choose?

| If you are... | Use this |
|---|---|
| A complete beginner, just exploring | DB Fiddle (browser) or DB Browser for SQLite |
| Learning on your own computer | SQLite + DB Browser |
| Learning seriously for a career | PostgreSQL + pgAdmin |
| Building web applications | PostgreSQL or MySQL |
| Following this full repository | PostgreSQL (primary) with SQLite fallback |

---

## Loading This Repository's Datasets

Once you have PostgreSQL installed:

```bash
# Clone this repository
git clone https://github.com/paulsentongo/sql-made-simple.git
cd sql-made-simple

# Create the learning database
createdb sql_made_simple

# Load the retail dataset
psql sql_made_simple < datasets/retail_store/create_tables_postgres.sql
psql sql_made_simple < datasets/retail_store/insert_data_postgres.sql

# Connect and verify
psql sql_made_simple
SELECT COUNT(*) FROM customers;
```

---

## 👉 Next: [SQL Lab Setup](sql-lab-setup.md)
