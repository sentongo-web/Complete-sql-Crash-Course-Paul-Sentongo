# Chapter 11 — SQL for Web Applications

> *"Every web app that stores data has a database behind it. When you learn SQL, you understand the foundation that every web framework is built on."*

---

## What You Will Learn
- How web apps use databases
- Schema design for a web application
- CRUD operations in a web context
- User authentication tables
- Sessions and tokens
- Database migrations
- Preventing SQL injection

---

## How Web Apps Use SQL

When you log into an app, post something, or make a purchase, SQL is running behind the scenes:

```
Browser → Web Server → Your Code (Python, Node, etc.) → SQL Database
```

Your code generates SQL queries, sends them to the database, and sends the result back to the browser.

---

## Schema for a Simple Blog App

```sql
-- Users table
CREATE TABLE users (
    user_id      SERIAL PRIMARY KEY,
    username     VARCHAR(50) UNIQUE NOT NULL,
    email        VARCHAR(200) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,        -- NEVER store plain-text passwords
    created_at   TIMESTAMP DEFAULT NOW(),
    last_login   TIMESTAMP,
    is_active    BOOLEAN DEFAULT TRUE,
    role         VARCHAR(20) DEFAULT 'reader'  -- 'reader', 'author', 'admin'
);

-- Posts table
CREATE TABLE posts (
    post_id      SERIAL PRIMARY KEY,
    author_id    INTEGER REFERENCES users(user_id),
    title        VARCHAR(300) NOT NULL,
    slug         VARCHAR(300) UNIQUE NOT NULL,   -- URL-friendly version of title
    body         TEXT NOT NULL,
    status       VARCHAR(20) DEFAULT 'draft',   -- 'draft', 'published', 'archived'
    published_at TIMESTAMP,
    created_at   TIMESTAMP DEFAULT NOW(),
    updated_at   TIMESTAMP DEFAULT NOW()
);

-- Tags table
CREATE TABLE tags (
    tag_id   SERIAL PRIMARY KEY,
    name     VARCHAR(100) UNIQUE NOT NULL,
    slug     VARCHAR(100) UNIQUE NOT NULL
);

-- Post-tag junction (many-to-many)
CREATE TABLE post_tags (
    post_id INTEGER REFERENCES posts(post_id) ON DELETE CASCADE,
    tag_id  INTEGER REFERENCES tags(tag_id) ON DELETE CASCADE,
    PRIMARY KEY (post_id, tag_id)
);

-- Comments
CREATE TABLE comments (
    comment_id SERIAL PRIMARY KEY,
    post_id    INTEGER REFERENCES posts(post_id) ON DELETE CASCADE,
    author_id  INTEGER REFERENCES users(user_id),
    body       TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    is_visible BOOLEAN DEFAULT TRUE
);
```

---

## CRUD Operations in a Web App

### Create (INSERT)

```sql
-- Register a new user
INSERT INTO users (username, email, password_hash)
VALUES ('amina_nalwanga', 'amina@blog.ug', '$2b$12$hashedpasswordhere')
RETURNING user_id, username, created_at;
-- RETURNING lets you get the new row without a second query

-- Publish a new post
INSERT INTO posts (author_id, title, slug, body, status, published_at)
VALUES (
    1,
    'Getting Started with SQL',
    'getting-started-with-sql',
    'SQL is the language of data...',
    'published',
    NOW()
)
RETURNING post_id;
```

### Read (SELECT)

```sql
-- Get all published posts for the homepage (newest first)
SELECT
    p.post_id,
    p.title,
    p.slug,
    p.published_at,
    u.username AS author,
    COUNT(c.comment_id) AS comment_count
FROM posts p
JOIN users u ON p.author_id = u.user_id
LEFT JOIN comments c ON p.post_id = c.post_id AND c.is_visible = TRUE
WHERE p.status = 'published'
GROUP BY p.post_id, p.title, p.slug, p.published_at, u.username
ORDER BY p.published_at DESC
LIMIT 10 OFFSET 0;  -- pagination: page 1

-- Get a single post by slug
SELECT
    p.*,
    u.username AS author_name,
    u.email AS author_email
FROM posts p
JOIN users u ON p.author_id = u.user_id
WHERE p.slug = 'getting-started-with-sql'
  AND p.status = 'published';

-- Search posts by keyword
SELECT post_id, title, published_at
FROM posts
WHERE status = 'published'
  AND (
      title ILIKE '%sql%'
      OR body ILIKE '%sql%'
  )
ORDER BY published_at DESC;
```

### Update (UPDATE)

```sql
-- Update a post
UPDATE posts
SET title = 'Getting Started with SQL in 2024',
    body  = 'Updated content...',
    updated_at = NOW()
WHERE post_id = 5
  AND author_id = 1;   -- can only update own posts

-- Record a login
UPDATE users
SET last_login = NOW()
WHERE user_id = 1;

-- Soft delete (mark as inactive, don't actually delete)
UPDATE users
SET is_active = FALSE
WHERE user_id = 42;
```

### Delete (DELETE)

```sql
-- Hard delete a comment (but usually you soft-delete)
DELETE FROM comments
WHERE comment_id = 100
  AND author_id = 1;   -- users can only delete their own

-- Because of ON DELETE CASCADE on comments and post_tags,
-- deleting a post also deletes its comments and tag links
DELETE FROM posts
WHERE post_id = 5
  AND author_id = 1;
```

---

## User Authentication

```sql
-- Session tokens table (for cookie-based sessions)
CREATE TABLE sessions (
    session_id    TEXT PRIMARY KEY,        -- random UUID
    user_id       INTEGER REFERENCES users(user_id) ON DELETE CASCADE,
    created_at    TIMESTAMP DEFAULT NOW(),
    expires_at    TIMESTAMP NOT NULL,
    ip_address    TEXT,
    user_agent    TEXT
);

-- Check if a session is valid
SELECT u.user_id, u.username, u.role
FROM sessions s
JOIN users u ON s.user_id = u.user_id
WHERE s.session_id = 'abc123def456'       -- from the browser cookie
  AND s.expires_at > NOW()
  AND u.is_active = TRUE;

-- Clean up expired sessions (run this daily)
DELETE FROM sessions WHERE expires_at < NOW();

-- API tokens (for mobile apps, APIs)
CREATE TABLE api_tokens (
    token_id    SERIAL PRIMARY KEY,
    user_id     INTEGER REFERENCES users(user_id) ON DELETE CASCADE,
    token_hash  TEXT UNIQUE NOT NULL,
    name        TEXT,                      -- e.g. 'mobile app', 'personal script'
    created_at  TIMESTAMP DEFAULT NOW(),
    last_used   TIMESTAMP,
    expires_at  TIMESTAMP,
    is_active   BOOLEAN DEFAULT TRUE
);
```

---

## Pagination

Almost every list in a web app needs pagination.

```sql
-- Page-based pagination (simple but can be inconsistent with new inserts)
SELECT post_id, title, published_at
FROM posts
WHERE status = 'published'
ORDER BY published_at DESC
LIMIT 10 OFFSET 20;   -- page 3 (skip 20, show 10)

-- Cursor-based pagination (better for real-time feeds)
-- First page:
SELECT post_id, title, published_at
FROM posts
WHERE status = 'published'
ORDER BY published_at DESC, post_id DESC
LIMIT 10;

-- Next page (use the last row's values as the cursor):
SELECT post_id, title, published_at
FROM posts
WHERE status = 'published'
  AND (published_at, post_id) < ('2024-11-10 12:00:00', 45)  -- cursor from last row
ORDER BY published_at DESC, post_id DESC
LIMIT 10;
```

---

## Database Migrations

Migrations are SQL scripts that change your database schema over time. Each migration is numbered and run in order.

```sql
-- Migration 001: initial schema
-- (your CREATE TABLE statements)

-- Migration 002: add profile picture to users
ALTER TABLE users
ADD COLUMN profile_pic_url TEXT;

-- Migration 003: add views count to posts
ALTER TABLE posts
ADD COLUMN view_count INTEGER DEFAULT 0;

-- Migration 004: add index for search performance
CREATE INDEX idx_posts_status_published_at ON posts (status, published_at DESC);

-- Migration 005: rename column (careful with this in production)
ALTER TABLE posts
RENAME COLUMN body TO content;
```

---

## SQL Injection — What It Is and How to Prevent It

SQL injection is the most dangerous database security issue. It happens when user input is concatenated directly into a SQL string.

```python
# DANGEROUS — never do this
user_input = "'; DROP TABLE users; --"
query = "SELECT * FROM users WHERE username = '" + user_input + "'"
# The resulting query: SELECT * FROM users WHERE username = ''; DROP TABLE users; --'
# This drops your users table!

# SAFE — use parameterized queries (placeholders)
query = "SELECT * FROM users WHERE username = %s"
cursor.execute(query, (user_input,))
# The database treats user_input as a data value, not SQL code
```

```sql
-- In SQL itself, you can use PREPARE for parameterized statements
PREPARE get_user AS
    SELECT user_id, username, email FROM users WHERE username = $1;

EXECUTE get_user('amina_nalwanga');    -- safe, $1 is treated as data
```

---

## Useful Queries for Web Apps

```sql
-- Count unread notifications for a user
SELECT COUNT(*) AS unread_count
FROM notifications
WHERE user_id = 1
  AND is_read = FALSE;

-- Get the full comment thread for a post
SELECT
    c.comment_id,
    c.body,
    c.created_at,
    u.username,
    u.profile_pic_url
FROM comments c
JOIN users u ON c.author_id = u.user_id
WHERE c.post_id = 10
  AND c.is_visible = TRUE
ORDER BY c.created_at ASC;

-- Get related posts (same tag)
SELECT DISTINCT p.post_id, p.title, p.slug
FROM posts p
JOIN post_tags pt ON p.post_id = pt.post_id
WHERE pt.tag_id IN (
    SELECT tag_id FROM post_tags WHERE post_id = 10  -- tags of current post
)
AND p.post_id != 10      -- exclude current post
AND p.status = 'published'
LIMIT 5;
```

---

## Practice Exercises

1. Write a query to get the 10 most commented posts in the last 30 days.
2. Write an UPDATE that marks a session as expired (set expires_at to NOW()) for a specific user_id.
3. Write a search query that finds posts containing a keyword in either the title or body, returning only published posts sorted by relevance (posts where the keyword appears in the title first).
4. Design a simple `likes` table and write a query that returns the like count for each post along with whether a specific user (user_id = 5) has liked each post.
5. Write a migration that adds a `bio` column (TEXT) and a `website_url` column (TEXT) to the `users` table.

---

## Next: [Chapter 12 — Database Design](../12-database-design/README.md)
