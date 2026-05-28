"""
generate_pdfs.py
Generates all PDF documents for SQL Made Simple repository.
Author: Paul Sentongo

PDFs Generated:
1. SQL Made Simple - Complete Learning Guide (main reference)
2. Beginner Cheat Sheet
3. Intermediate Cheat Sheet
4. SQL Joins Visual Guide
5. VSCode + GitHub Setup Guide
6. Interview Preparation Guide
"""

from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm, mm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle,
    HRFlowable, PageBreak, KeepTogether
)
from reportlab.lib.enums import TA_LEFT, TA_CENTER, TA_RIGHT
from reportlab.pdfbase import pdfmetrics
import os

# ── Color Palette ────────────────────────────────────────────
DARK_BLUE    = colors.HexColor('#1a237e')
MEDIUM_BLUE  = colors.HexColor('#1565c0')
LIGHT_BLUE   = colors.HexColor('#e3f2fd')
ACCENT_TEAL  = colors.HexColor('#00897b')
LIGHT_TEAL   = colors.HexColor('#e0f2f1')
DARK_GREY    = colors.HexColor('#212121')
MED_GREY     = colors.HexColor('#616161')
LIGHT_GREY   = colors.HexColor('#f5f5f5')
WHITE        = colors.white
ORANGE       = colors.HexColor('#e65100')
LIGHT_ORANGE = colors.HexColor('#fff3e0')
GREEN        = colors.HexColor('#2e7d32')
LIGHT_GREEN  = colors.HexColor('#e8f5e9')
RED          = colors.HexColor('#c62828')
LIGHT_RED    = colors.HexColor('#ffebee')

OUTPUT_DIR = "/home/claude/sql-made-simple/assets"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# ── Style Factory ────────────────────────────────────────────
def make_styles():
    base = getSampleStyleSheet()
    s = {}

    s['cover_title'] = ParagraphStyle('cover_title',
        fontSize=32, leading=40, textColor=WHITE,
        fontName='Helvetica-Bold', alignment=TA_CENTER, spaceAfter=8)

    s['cover_subtitle'] = ParagraphStyle('cover_subtitle',
        fontSize=16, leading=22, textColor=colors.HexColor('#bbdefb'),
        fontName='Helvetica', alignment=TA_CENTER, spaceAfter=4)

    s['cover_author'] = ParagraphStyle('cover_author',
        fontSize=13, leading=18, textColor=colors.HexColor('#90caf9'),
        fontName='Helvetica-BoldOblique', alignment=TA_CENTER)

    s['h1'] = ParagraphStyle('h1',
        fontSize=20, leading=26, textColor=DARK_BLUE,
        fontName='Helvetica-Bold', spaceBefore=18, spaceAfter=8,
        borderPad=4)

    s['h2'] = ParagraphStyle('h2',
        fontSize=15, leading=20, textColor=MEDIUM_BLUE,
        fontName='Helvetica-Bold', spaceBefore=14, spaceAfter=6)

    s['h3'] = ParagraphStyle('h3',
        fontSize=12, leading=16, textColor=ACCENT_TEAL,
        fontName='Helvetica-Bold', spaceBefore=10, spaceAfter=4)

    s['body'] = ParagraphStyle('body',
        fontSize=10, leading=15, textColor=DARK_GREY,
        fontName='Helvetica', spaceBefore=3, spaceAfter=3)

    s['body_small'] = ParagraphStyle('body_small',
        fontSize=9, leading=13, textColor=MED_GREY,
        fontName='Helvetica', spaceBefore=2, spaceAfter=2)

    s['code'] = ParagraphStyle('code',
        fontSize=8.5, leading=13, textColor=colors.HexColor('#1a1a2e'),
        fontName='Courier', spaceBefore=2, spaceAfter=2,
        leftIndent=8, rightIndent=8)

    s['code_comment'] = ParagraphStyle('code_comment',
        fontSize=8.5, leading=13, textColor=colors.HexColor('#5c8a32'),
        fontName='Courier-Oblique', spaceBefore=0, spaceAfter=0,
        leftIndent=8)

    s['callout'] = ParagraphStyle('callout',
        fontSize=10, leading=15, textColor=DARK_BLUE,
        fontName='Helvetica-BoldOblique', spaceBefore=4, spaceAfter=4,
        leftIndent=12)

    s['tip'] = ParagraphStyle('tip',
        fontSize=10, leading=15, textColor=GREEN,
        fontName='Helvetica-Bold', spaceBefore=4, spaceAfter=4,
        leftIndent=12)

    s['warning'] = ParagraphStyle('warning',
        fontSize=10, leading=15, textColor=RED,
        fontName='Helvetica-Bold', spaceBefore=4, spaceAfter=4,
        leftIndent=12)

    s['toc_item'] = ParagraphStyle('toc_item',
        fontSize=10, leading=16, textColor=DARK_GREY,
        fontName='Helvetica', leftIndent=12)

    s['toc_chapter'] = ParagraphStyle('toc_chapter',
        fontSize=11, leading=16, textColor=MEDIUM_BLUE,
        fontName='Helvetica-Bold', leftIndent=0, spaceBefore=6)

    s['footer'] = ParagraphStyle('footer',
        fontSize=8, leading=10, textColor=MED_GREY,
        fontName='Helvetica', alignment=TA_CENTER)

    return s

# ── Reusable Components ──────────────────────────────────────

def code_block(lines, s, bg=LIGHT_GREY, border=MEDIUM_BLUE):
    """Render a list of SQL/code lines in a styled box."""
    rows = []
    for line in lines:
        if line.strip().startswith('--'):
            rows.append([Paragraph(line, s['code_comment'])])
        else:
            rows.append([Paragraph(line if line else ' ', s['code'])])
    t = Table(rows, colWidths=[16*cm])
    t.setStyle(TableStyle([
        ('BACKGROUND',  (0,0), (-1,-1), bg),
        ('LEFTPADDING', (0,0), (-1,-1), 8),
        ('RIGHTPADDING',(0,0), (-1,-1), 8),
        ('TOPPADDING',  (0,0), (-1,-1), 6),
        ('BOTTOMPADDING',(0,0),(-1,-1), 6),
        ('BOX',         (0,0), (-1,-1), 0.8, border),
        ('ROWBACKGROUNDS',(0,0),(-1,-1), [bg, colors.HexColor('#eeeeee')]),
    ]))
    return t

def info_box(text, s, style='tip'):
    icons = {'tip': '✅  TIP: ', 'warning': '⚠️  WATCH OUT: ', 'note': 'ℹ️  NOTE: '}
    prefix = icons.get(style, '')
    bg = {'tip': LIGHT_GREEN, 'warning': LIGHT_RED, 'note': LIGHT_BLUE}.get(style, LIGHT_BLUE)
    border_col = {'tip': GREEN, 'warning': RED, 'note': MEDIUM_BLUE}.get(style, MEDIUM_BLUE)
    t = Table([[Paragraph(prefix + text, s[style if style in s else 'callout'])]],
              colWidths=[16*cm])
    t.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), bg),
        ('BOX', (0,0), (-1,-1), 1, border_col),
        ('LEFTPADDING', (0,0), (-1,-1), 10),
        ('RIGHTPADDING', (0,0), (-1,-1), 10),
        ('TOPPADDING', (0,0), (-1,-1), 8),
        ('BOTTOMPADDING', (0,0), (-1,-1), 8),
    ]))
    return t

def section_divider(s):
    return HRFlowable(width="100%", thickness=1, color=LIGHT_BLUE,
                      spaceAfter=6, spaceBefore=6)

def data_table(headers, rows, s, col_widths=None):
    data = [headers] + rows
    if col_widths is None:
        col_widths = [16*cm / len(headers)] * len(headers)
    t = Table(data, colWidths=col_widths)
    t.setStyle(TableStyle([
        ('BACKGROUND',    (0,0), (-1,0),  DARK_BLUE),
        ('TEXTCOLOR',     (0,0), (-1,0),  WHITE),
        ('FONTNAME',      (0,0), (-1,0),  'Helvetica-Bold'),
        ('FONTSIZE',      (0,0), (-1,0),  9),
        ('FONTSIZE',      (0,1), (-1,-1), 8.5),
        ('FONTNAME',      (0,1), (-1,-1), 'Helvetica'),
        ('ROWBACKGROUNDS',(0,1), (-1,-1), [WHITE, LIGHT_GREY]),
        ('GRID',          (0,0), (-1,-1), 0.4, colors.HexColor('#bdbdbd')),
        ('LEFTPADDING',   (0,0), (-1,-1), 6),
        ('RIGHTPADDING',  (0,0), (-1,-1), 6),
        ('TOPPADDING',    (0,0), (-1,-1), 5),
        ('BOTTOMPADDING', (0,0), (-1,-1), 5),
        ('VALIGN',        (0,0), (-1,-1), 'TOP'),
    ]))
    return t

# ══════════════════════════════════════════════════════════════
# PDF 1: BEGINNER CHEAT SHEET
# ══════════════════════════════════════════════════════════════
def build_beginner_cheat_sheet():
    path = f"{OUTPUT_DIR}/sql-beginner-cheat-sheet.pdf"
    doc = SimpleDocTemplate(path, pagesize=A4,
        leftMargin=1.8*cm, rightMargin=1.8*cm,
        topMargin=2*cm, bottomMargin=2*cm)
    s = make_styles()
    story = []

    # Cover header
    cover = Table([[
        Paragraph('SQL Made Simple', s['cover_title']),
    ]], colWidths=[17*cm])
    cover.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), DARK_BLUE),
        ('TOPPADDING', (0,0), (-1,-1), 20),
        ('BOTTOMPADDING', (0,0), (-1,-1), 12),
        ('LEFTPADDING', (0,0), (-1,-1), 12),
    ]))
    story.append(cover)

    sub = Table([[
        Paragraph('Beginner SQL Cheat Sheet', s['cover_subtitle']),
    ], [
        Paragraph('Author: Paul Sentongo  |  github.com/paulsentongo/sql-made-simple', s['cover_author']),
    ]], colWidths=[17*cm])
    sub.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), MEDIUM_BLUE),
        ('TOPPADDING', (0,0), (-1,-1), 8),
        ('BOTTOMPADDING', (0,0), (-1,-1), 12),
    ]))
    story.append(sub)
    story.append(Spacer(1, 0.4*cm))

    # ── Section 1: Data Types ──
    story.append(Paragraph('Data Types Quick Reference', s['h2']))
    headers = ['Type', 'Use For', 'Example Value']
    rows = [
        ['SERIAL / BIGSERIAL', 'Auto-increment primary keys', '1, 2, 3...'],
        ['INTEGER (INT)', 'Whole numbers', '42, -7, 1000'],
        ['DECIMAL(p, s)', 'Money and exact decimals', '9999.99'],
        ['FLOAT / REAL', 'Approximate decimals', '3.14159'],
        ['VARCHAR(n)', 'Text up to n characters', "'Kampala'"],
        ['TEXT', 'Unlimited text', 'Long descriptions'],
        ['BOOLEAN', 'True or false', 'TRUE, FALSE'],
        ['DATE', 'Calendar date only', "'2024-11-15'"],
        ['TIMESTAMP', 'Date and time together', "'2024-11-15 14:30:00'"],
        ['CHAR(n)', 'Fixed-length text', "'UG', 'KE'"],
    ]
    story.append(data_table(headers, rows, s,
        col_widths=[4.5*cm, 6.5*cm, 5*cm]))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 2: Creating Tables ──
    story.append(Paragraph('Creating Tables', s['h2']))
    story.append(code_block([
        "CREATE TABLE customers (",
        "    customer_id  SERIAL PRIMARY KEY,",
        "    first_name   VARCHAR(100) NOT NULL,",
        "    last_name    VARCHAR(100) NOT NULL,",
        "    email        VARCHAR(200) UNIQUE,",
        "    country      VARCHAR(100) DEFAULT 'Uganda',",
        "    created_at   TIMESTAMP DEFAULT NOW()",
        ");",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 3: INSERT ──
    story.append(Paragraph('Inserting Data', s['h2']))
    story.append(code_block([
        "-- Insert one row",
        "INSERT INTO customers (first_name, last_name, country)",
        "VALUES ('Amina', 'Nalwanga', 'Uganda');",
        "",
        "-- Insert multiple rows",
        "INSERT INTO customers (first_name, last_name, country)",
        "VALUES",
        "    ('John',  'Okello', 'Kenya'),",
        "    ('Grace', 'Mensah', 'Ghana');",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 4: SELECT ──
    story.append(Paragraph('Selecting Data', s['h2']))
    story.append(code_block([
        "SELECT * FROM customers;                    -- all columns",
        "SELECT first_name, country FROM customers;  -- specific columns",
        "SELECT first_name AS name FROM customers;   -- with alias",
        "SELECT DISTINCT country FROM customers;     -- unique values only",
        "SELECT * FROM customers LIMIT 10;           -- first 10 rows",
        "SELECT * FROM customers LIMIT 10 OFFSET 20; -- rows 21-30",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 5: WHERE operators ──
    story.append(Paragraph('WHERE Clause Operators', s['h2']))
    headers = ['Operator', 'Meaning', 'Example']
    rows = [
        ['=', 'Equal to', "WHERE country = 'Uganda'"],
        ['!=  or  <>', 'Not equal to', "WHERE country != 'Uganda'"],
        ['>, >=, <, <=', 'Greater / Less than', 'WHERE price > 10000'],
        ['BETWEEN a AND b', 'Inclusive range', 'WHERE price BETWEEN 100 AND 500'],
        ['IN (list)', 'Match any in list', "WHERE country IN ('UG','KE')"],
        ['LIKE pattern', 'Pattern match (% = any chars)', "WHERE name LIKE 'A%'"],
        ['IS NULL', 'Missing value', 'WHERE email IS NULL'],
        ['IS NOT NULL', 'Has a value', 'WHERE email IS NOT NULL'],
        ['AND', 'Both conditions true', 'WHERE x AND y'],
        ['OR', 'Either condition true', 'WHERE x OR y'],
        ['NOT', 'Negate condition', 'WHERE NOT x'],
    ]
    story.append(data_table(headers, rows, s,
        col_widths=[3.5*cm, 4.5*cm, 8*cm]))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 6: ORDER BY and LIMIT ──
    story.append(Paragraph('Sorting & Limiting', s['h2']))
    story.append(code_block([
        "ORDER BY last_name ASC       -- A to Z",
        "ORDER BY price DESC          -- highest first",
        "ORDER BY country, last_name  -- multiple columns",
        "LIMIT 10                     -- first 10 rows",
        "LIMIT 10 OFFSET 20           -- rows 21-30 (page 3)",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 7: Aggregates ──
    story.append(Paragraph('Aggregate Functions', s['h2']))
    story.append(code_block([
        "SELECT COUNT(*)              AS total_rows      FROM orders;",
        "SELECT COUNT(email)          AS has_email       FROM customers;",
        "SELECT COUNT(DISTINCT country) AS unique_countries FROM customers;",
        "SELECT SUM(total_amount)     AS revenue         FROM orders;",
        "SELECT ROUND(AVG(price), 2)  AS avg_price       FROM products;",
        "SELECT MIN(price), MAX(price)                   FROM products;",
        "",
        "-- GROUP BY",
        "SELECT country, COUNT(*) AS cnt",
        "FROM customers",
        "GROUP BY country",
        "ORDER BY cnt DESC;",
        "",
        "-- HAVING (filter groups, not rows)",
        "SELECT country, COUNT(*) AS cnt",
        "FROM customers",
        "GROUP BY country",
        "HAVING COUNT(*) > 2;",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 8: UPDATE and DELETE ──
    story.append(Paragraph('Updating & Deleting Data', s['h2']))
    story.append(code_block([
        "-- Update specific rows",
        "UPDATE customers",
        "SET loyalty_points = 1000",
        "WHERE customer_id = 5;",
        "",
        "-- Delete specific rows (ALWAYS use WHERE!)",
        "DELETE FROM orders",
        "WHERE status = 'cancelled';",
    ], s))

    story.append(info_box(
        "Always use WHERE with UPDATE and DELETE. Without it, you affect EVERY row!",
        s, 'warning'))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 9: Query Execution Order ──
    story.append(Paragraph('SQL Query Execution Order', s['h2']))
    headers = ['Step', 'Clause', 'What It Does']
    rows = [
        ['1', 'FROM', 'Choose the table(s)'],
        ['2', 'JOIN', 'Connect additional tables'],
        ['3', 'WHERE', 'Filter individual rows'],
        ['4', 'GROUP BY', 'Group rows into buckets'],
        ['5', 'HAVING', 'Filter the groups'],
        ['6', 'SELECT', 'Choose which columns to show'],
        ['7', 'DISTINCT', 'Remove duplicate rows'],
        ['8', 'ORDER BY', 'Sort the result'],
        ['9', 'LIMIT/OFFSET', 'Restrict number of rows returned'],
    ]
    story.append(data_table(headers, rows, s,
        col_widths=[1.5*cm, 3.5*cm, 11*cm]))
    story.append(Spacer(1, 0.3*cm))

    # ── Section 10: Quick Tips ──
    story.append(Paragraph('Quick Performance Tips', s['h2']))
    story.append(info_box(
        "Select only the columns you need. Avoid SELECT * in production — it's slower and uses more memory.",
        s, 'tip'))
    story.append(Spacer(1, 0.2*cm))
    story.append(info_box(
        "Filter early. Put your most selective WHERE conditions first to reduce data quickly.",
        s, 'tip'))
    story.append(Spacer(1, 0.2*cm))
    story.append(info_box(
        "Use LIMIT when exploring. Always add LIMIT 100 when testing on large tables.",
        s, 'tip'))

    # Footer
    story.append(Spacer(1, 0.5*cm))
    story.append(HRFlowable(width="100%", thickness=0.5, color=MEDIUM_BLUE))
    story.append(Paragraph(
        'SQL Made Simple by Paul Sentongo  |  github.com/paulsentongo/sql-made-simple  |  More chapters in the full repository',
        s['footer']))

    doc.build(story)
    print(f"  ✅ Created: {path}")
    return path


# ══════════════════════════════════════════════════════════════
# PDF 2: INTERMEDIATE CHEAT SHEET
# ══════════════════════════════════════════════════════════════
def build_intermediate_cheat_sheet():
    path = f"{OUTPUT_DIR}/sql-intermediate-cheat-sheet.pdf"
    doc = SimpleDocTemplate(path, pagesize=A4,
        leftMargin=1.8*cm, rightMargin=1.8*cm,
        topMargin=2*cm, bottomMargin=2*cm)
    s = make_styles()
    story = []

    # Cover
    cover = Table([[Paragraph('SQL Made Simple', s['cover_title'])]], colWidths=[17*cm])
    cover.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), ACCENT_TEAL),
        ('TOPPADDING', (0,0), (-1,-1), 20),
        ('BOTTOMPADDING', (0,0), (-1,-1), 12),
    ]))
    story.append(cover)
    sub = Table([[
        Paragraph('Intermediate SQL Cheat Sheet', s['cover_subtitle']),
    ], [
        Paragraph('JOINs · Aggregation · Subqueries · CTEs · Window Functions', s['cover_author']),
    ], [
        Paragraph('Author: Paul Sentongo  |  github.com/paulsentongo/sql-made-simple', s['cover_author']),
    ]], colWidths=[17*cm])
    sub.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor('#00695c')),
        ('TOPPADDING', (0,0), (-1,-1), 6),
        ('BOTTOMPADDING', (0,0), (-1,-1), 10),
    ]))
    story.append(sub)
    story.append(Spacer(1, 0.4*cm))

    # JOINs
    story.append(Paragraph('JOIN Types', s['h2']))
    headers = ['JOIN Type', 'Returns', 'Use When...']
    rows = [
        ['INNER JOIN', 'Rows matching in BOTH tables', 'You need only fully matched rows'],
        ['LEFT JOIN', 'All left rows + matching right (NULLs if no match)', 'You need all left rows regardless of match'],
        ['RIGHT JOIN', 'All right rows + matching left', 'Rarely used; rearrange and use LEFT instead'],
        ['FULL OUTER JOIN', 'All rows from both, NULLs where no match', 'Data reconciliation, auditing'],
        ['CROSS JOIN', 'Every combination of left x right', 'Generating all possible combinations'],
        ['SELF JOIN', 'Table joined to itself', 'Hierarchies, comparisons within same table'],
    ]
    story.append(data_table(headers, rows, s, col_widths=[3.5*cm, 6*cm, 6.5*cm]))
    story.append(Spacer(1, 0.3*cm))

    story.append(code_block([
        "-- INNER JOIN (only matches)",
        "SELECT c.name, o.amount",
        "FROM customers c",
        "JOIN orders o ON c.customer_id = o.customer_id;",
        "",
        "-- LEFT JOIN (all customers, even without orders)",
        "SELECT c.name, COALESCE(SUM(o.amount), 0) AS spent",
        "FROM customers c",
        "LEFT JOIN orders o ON c.customer_id = o.customer_id",
        "GROUP BY c.customer_id, c.name;",
        "",
        "-- Three-table JOIN",
        "SELECT c.name, p.product_name, oi.quantity",
        "FROM orders o",
        "JOIN customers c    ON o.customer_id  = c.customer_id",
        "JOIN order_items oi ON o.order_id      = oi.order_id",
        "JOIN products p     ON oi.product_id   = p.product_id;",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # Subqueries
    story.append(Paragraph('Subqueries', s['h2']))
    story.append(code_block([
        "-- Subquery in WHERE (filter using another query's result)",
        "SELECT name FROM customers",
        "WHERE customer_id IN (SELECT customer_id FROM orders);",
        "",
        "-- Subquery in FROM (derived table — must have alias)",
        "SELECT * FROM (",
        "    SELECT customer_id, SUM(amount) AS total",
        "    FROM orders GROUP BY customer_id",
        ") AS summary",
        "WHERE total > 100000;",
        "",
        "-- EXISTS (faster than IN for large tables)",
        "SELECT name FROM customers c",
        "WHERE EXISTS (",
        "    SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id",
        ");",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # CTEs
    story.append(Paragraph('Common Table Expressions (WITH clause)', s['h2']))
    story.append(code_block([
        "-- Single CTE",
        "WITH monthly_revenue AS (",
        "    SELECT DATE_TRUNC('month', order_date) AS month,",
        "           SUM(total_amount) AS revenue",
        "    FROM orders GROUP BY 1",
        ")",
        "SELECT month, revenue,",
        "       revenue - LAG(revenue) OVER (ORDER BY month) AS change",
        "FROM monthly_revenue;",
        "",
        "-- Multiple CTEs (chain them)",
        "WITH",
        "sales AS (SELECT customer_id, SUM(amount) AS total FROM orders GROUP BY 1),",
        "tiers AS (SELECT *, CASE WHEN total > 500000 THEN 'VIP' ELSE 'Standard' END AS tier",
        "          FROM sales)",
        "SELECT c.name, t.total, t.tier",
        "FROM tiers t JOIN customers c ON t.customer_id = c.customer_id;",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # Window functions
    story.append(Paragraph('Window Functions', s['h2']))
    story.append(code_block([
        "-- Syntax: function() OVER (PARTITION BY ... ORDER BY ...)",
        "",
        "-- Ranking",
        "ROW_NUMBER() OVER (ORDER BY salary DESC)          -- 1,2,3,4",
        "RANK()       OVER (ORDER BY salary DESC)          -- 1,2,2,4",
        "DENSE_RANK() OVER (ORDER BY salary DESC)          -- 1,2,2,3",
        "",
        "-- Rank within groups",
        "RANK() OVER (PARTITION BY dept ORDER BY salary DESC)",
        "",
        "-- Running total",
        "SUM(amount) OVER (ORDER BY date)",
        "",
        "-- Compare to previous/next row",
        "LAG(amount)  OVER (ORDER BY date)  -- previous row",
        "LEAD(amount) OVER (ORDER BY date)  -- next row",
        "",
        "-- Moving average (3-row window)",
        "AVG(amount) OVER (ORDER BY date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)",
        "",
        "-- Percentage of total",
        "amount / SUM(amount) OVER () * 100",
    ], s))
    story.append(Spacer(1, 0.3*cm))

    # String functions
    story.append(Paragraph('Key String & Date Functions', s['h2']))
    headers = ['Function', 'Description', 'Example']
    rows = [
        ['UPPER(text)', 'Convert to uppercase', "UPPER('hello') → 'HELLO'"],
        ['LOWER(text)', 'Convert to lowercase', "LOWER('HELLO') → 'hello'"],
        ['INITCAP(text)', 'Title case', "INITCAP('hello world') → 'Hello World'"],
        ['TRIM(text)', 'Remove spaces both ends', "TRIM('  hi  ') → 'hi'"],
        ['LENGTH(text)', 'Count characters', "LENGTH('hello') → 5"],
        ['REPLACE(t, old, new)', 'Replace substring', "REPLACE('cat', 'c', 'b') → 'bat'"],
        ['COALESCE(a, b)', 'Return first non-NULL', 'COALESCE(NULL, 0) → 0'],
        ['NOW()', 'Current timestamp', '2024-11-15 14:30:00'],
        ['CURRENT_DATE', 'Today', '2024-11-15'],
        ['DATE_TRUNC(unit, ts)', 'Truncate to unit', "DATE_TRUNC('month', NOW())"],
        ['EXTRACT(part FROM d)', 'Get date part', 'EXTRACT(YEAR FROM date)'],
    ]
    story.append(data_table(headers, rows, s, col_widths=[4*cm, 5*cm, 7*cm]))

    # Footer
    story.append(Spacer(1, 0.5*cm))
    story.append(HRFlowable(width="100%", thickness=0.5, color=ACCENT_TEAL))
    story.append(Paragraph(
        'SQL Made Simple by Paul Sentongo  |  github.com/paulsentongo/sql-made-simple',
        s['footer']))

    doc.build(story)
    print(f"  ✅ Created: {path}")
    return path


# ══════════════════════════════════════════════════════════════
# PDF 3: JOINS VISUAL GUIDE
# ══════════════════════════════════════════════════════════════
def build_joins_guide():
    path = f"{OUTPUT_DIR}/sql-joins-visual-guide.pdf"
    doc = SimpleDocTemplate(path, pagesize=A4,
        leftMargin=1.8*cm, rightMargin=1.8*cm,
        topMargin=2*cm, bottomMargin=2*cm)
    s = make_styles()
    story = []

    # Cover
    cover = Table([[Paragraph('SQL JOINs', s['cover_title']),
                    Paragraph('Visual Guide', s['cover_subtitle'])]], colWidths=[17*cm])
    cover.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor('#4a148c')),
        ('SPAN', (0,0), (-1,-1)),
        ('TOPPADDING', (0,0), (-1,-1), 24),
        ('BOTTOMPADDING', (0,0), (-1,-1), 14),
    ]))
    story.append(cover)
    story.append(Spacer(1, 0.5*cm))

    # The Setup
    story.append(Paragraph('The Setup: Two Simple Tables', s['h2']))
    story.append(Paragraph(
        'All JOIN examples below use these two tables. Notice the edge cases: '
        'customer 5 (Fatima) has no orders, and order 105 references a non-existent customer.',
        s['body']))
    story.append(Spacer(1, 0.3*cm))

    # Show the two tables side by side
    left_t = Table([
        ['CUSTOMERS'],
        ['customer_id', 'name'],
        ['1', 'Amina'],
        ['2', 'John'],
        ['3', 'Grace'],
        ['4', 'Samuel'],
        ['5', 'Fatima ← no orders'],
    ], colWidths=[3*cm, 4.5*cm])
    left_t.setStyle(TableStyle([
        ('SPAN',         (0,0),(1,0)),
        ('BACKGROUND',   (0,0),(1,0), DARK_BLUE),
        ('TEXTCOLOR',    (0,0),(1,0), WHITE),
        ('BACKGROUND',   (0,1),(1,1), MEDIUM_BLUE),
        ('TEXTCOLOR',    (0,1),(1,1), WHITE),
        ('FONTNAME',     (0,0),(1,1), 'Helvetica-Bold'),
        ('FONTSIZE',     (0,0),(1,-1), 9),
        ('ALIGN',        (0,0),(1,0), 'CENTER'),
        ('ROWBACKGROUNDS',(0,2),(1,-1), [WHITE, LIGHT_GREY]),
        ('GRID',         (0,0),(1,-1), 0.5, colors.grey),
        ('LEFTPADDING',  (0,0),(1,-1), 6),
        ('TOPPADDING',   (0,0),(1,-1), 4),
        ('BOTTOMPADDING',(0,0),(1,-1), 4),
    ]))

    right_t = Table([
        ['ORDERS'],
        ['order_id', 'cust_id', 'amount'],
        ['101', '1', '45,000'],
        ['102', '2', '22,000'],
        ['103', '1', '67,000'],
        ['104', '3', '78,000'],
        ['105', '6 ← missing!', '15,000'],
    ], colWidths=[2*cm, 3.5*cm, 3*cm])
    right_t.setStyle(TableStyle([
        ('SPAN',         (0,0),(2,0)),
        ('BACKGROUND',   (0,0),(2,0), ACCENT_TEAL),
        ('TEXTCOLOR',    (0,0),(2,0), WHITE),
        ('BACKGROUND',   (0,1),(2,1), colors.HexColor('#00695c')),
        ('TEXTCOLOR',    (0,1),(2,1), WHITE),
        ('FONTNAME',     (0,0),(2,1), 'Helvetica-Bold'),
        ('FONTSIZE',     (0,0),(2,-1), 9),
        ('ALIGN',        (0,0),(2,0), 'CENTER'),
        ('ROWBACKGROUNDS',(0,2),(2,-1), [WHITE, LIGHT_TEAL]),
        ('GRID',         (0,0),(2,-1), 0.5, colors.grey),
        ('LEFTPADDING',  (0,0),(2,-1), 6),
        ('TOPPADDING',   (0,0),(2,-1), 4),
        ('BOTTOMPADDING',(0,0),(2,-1), 4),
    ]))

    both = Table([[left_t, Paragraph('', s['body']), right_t]],
                 colWidths=[7.5*cm, 1*cm, 8.5*cm])
    story.append(both)
    story.append(Spacer(1, 0.5*cm))

    # Each JOIN type
    join_types = [
        {
            'name': 'INNER JOIN — Only Rows That Match in Both Tables',
            'color': DARK_BLUE,
            'description': 'Returns only rows where the join condition is satisfied in BOTH tables. Rows with no match are excluded.',
            'sql': [
                "SELECT c.name, o.order_id, o.amount",
                "FROM customers c",
                "INNER JOIN orders o ON c.customer_id = o.customer_id;",
            ],
            'result': [
                ['name', 'order_id', 'amount'],
                ['Amina', '101', '45,000'],
                ['John', '102', '22,000'],
                ['Amina', '103', '67,000'],
                ['Grace', '104', '78,000'],
            ],
            'note': 'Samuel, Fatima → excluded (no orders). Order 105 → excluded (no customer).',
            'use_when': 'You only want rows with a match in both tables (most common).',
        },
        {
            'name': 'LEFT JOIN — All Left Rows + Matching Right',
            'color': ACCENT_TEAL,
            'description': 'Returns ALL rows from the left table. For rows with no match in the right table, NULL is returned for right-table columns.',
            'sql': [
                "SELECT c.name, o.order_id, o.amount",
                "FROM customers c",
                "LEFT JOIN orders o ON c.customer_id = o.customer_id;",
            ],
            'result': [
                ['name', 'order_id', 'amount'],
                ['Amina', '101', '45,000'],
                ['John', '102', '22,000'],
                ['Amina', '103', '67,000'],
                ['Grace', '104', '78,000'],
                ['Samuel', 'NULL', 'NULL'],
                ['Fatima', 'NULL', 'NULL'],
            ],
            'note': 'Samuel and Fatima appear with NULL — they have no orders but we still see them.',
            'use_when': 'Find all items regardless of whether a match exists (e.g., all customers including those with no orders).',
        },
        {
            'name': 'FULL OUTER JOIN — Everything from Both Tables',
            'color': colors.HexColor('#6a1b9a'),
            'description': 'Returns ALL rows from BOTH tables, with NULLs on either side where no match exists.',
            'sql': [
                "SELECT c.name, o.order_id, o.amount",
                "FROM customers c",
                "FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;",
            ],
            'result': [
                ['name', 'order_id', 'amount'],
                ['Amina', '101', '45,000'],
                ['John', '102', '22,000'],
                ['Amina', '103', '67,000'],
                ['Grace', '104', '78,000'],
                ['NULL', '105', '15,000'],
                ['Samuel', 'NULL', 'NULL'],
                ['Fatima', 'NULL', 'NULL'],
            ],
            'note': 'Every row from both tables appears. NULLs fill in where there is no match.',
            'use_when': 'Data reconciliation: find all mismatches and gaps between two datasets.',
        },
    ]

    for jt in join_types:
        story.append(Paragraph(jt['name'], s['h2']))
        story.append(Paragraph(jt['description'], s['body']))
        story.append(Spacer(1, 0.2*cm))
        story.append(code_block(jt['sql'], s))
        story.append(Spacer(1, 0.2*cm))

        # Result table
        res_data = jt['result']
        result_t = Table(res_data, colWidths=[4*cm, 3.5*cm, 3.5*cm, 5*cm][:len(res_data[0])])
        result_t.setStyle(TableStyle([
            ('BACKGROUND',    (0,0),(-1,0), jt['color']),
            ('TEXTCOLOR',     (0,0),(-1,0), WHITE),
            ('FONTNAME',      (0,0),(-1,0), 'Helvetica-Bold'),
            ('FONTSIZE',      (0,0),(-1,-1), 9),
            ('ROWBACKGROUNDS',(0,1),(-1,-1), [WHITE, LIGHT_GREY]),
            ('GRID',          (0,0),(-1,-1), 0.4, colors.grey),
            ('LEFTPADDING',   (0,0),(-1,-1), 6),
            ('TOPPADDING',    (0,0),(-1,-1), 4),
            ('BOTTOMPADDING', (0,0),(-1,-1), 4),
        ]))
        story.append(result_t)
        story.append(Spacer(1, 0.15*cm))
        story.append(info_box(jt['note'], s, 'note'))
        story.append(Paragraph(f"<b>Use when:</b> {jt['use_when']}", s['body_small']))
        story.append(Spacer(1, 0.4*cm))
        story.append(section_divider(s))

    # Summary table
    story.append(Paragraph('Quick Summary: All JOIN Types', s['h2']))
    headers = ['JOIN Type', 'Includes', 'Typical Use Case']
    rows = [
        ['INNER JOIN', 'Only matched rows', 'Get order data with customer names'],
        ['LEFT JOIN', 'All left + matched right', 'All customers (with or without orders)'],
        ['RIGHT JOIN', 'All right + matched left', 'Rare — rearrange to use LEFT instead'],
        ['FULL OUTER JOIN', 'Everything from both', 'Find mismatches between two datasets'],
        ['CROSS JOIN', 'All combinations A×B', 'Generate size × color product variants'],
        ['SELF JOIN', 'Table with itself', 'Employee → manager hierarchy'],
    ]
    story.append(data_table(headers, rows, s, col_widths=[3.5*cm, 5*cm, 7.5*cm]))

    story.append(Spacer(1, 0.5*cm))
    story.append(HRFlowable(width="100%", thickness=0.5, color=colors.HexColor('#6a1b9a')))
    story.append(Paragraph(
        'SQL Made Simple by Paul Sentongo  |  Chapter 05: Joins Made Simple',
        s['footer']))

    doc.build(story)
    print(f"  ✅ Created: {path}")
    return path


# ══════════════════════════════════════════════════════════════
# PDF 4: INTERVIEW PREP GUIDE
# ══════════════════════════════════════════════════════════════
def build_interview_guide():
    path = f"{OUTPUT_DIR}/sql-interview-prep.pdf"
    doc = SimpleDocTemplate(path, pagesize=A4,
        leftMargin=1.8*cm, rightMargin=1.8*cm,
        topMargin=2*cm, bottomMargin=2*cm)
    s = make_styles()
    story = []

    cover = Table([[Paragraph('SQL Interview Preparation', s['cover_title'])]], colWidths=[17*cm])
    cover.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), ORANGE),
        ('TOPPADDING', (0,0), (-1,-1), 20),
        ('BOTTOMPADDING', (0,0), (-1,-1), 10),
    ]))
    story.append(cover)
    sub = Table([[
        Paragraph('50 Essential Questions & Answers', s['cover_subtitle']),
    ], [
        Paragraph('Author: Paul Sentongo  |  SQL Made Simple', s['cover_author']),
    ]], colWidths=[17*cm])
    sub.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), colors.HexColor('#bf360c')),
        ('TOPPADDING', (0,0), (-1,-1), 8),
        ('BOTTOMPADDING', (0,0), (-1,-1), 12),
    ]))
    story.append(sub)
    story.append(Spacer(1, 0.5*cm))

    questions = [
        # (category, question, answer)
        ("FUNDAMENTALS", "What is SQL?",
         "SQL (Structured Query Language) is the standard language for managing and querying relational databases. It handles data querying (SELECT), manipulation (INSERT/UPDATE/DELETE), definition (CREATE/ALTER/DROP), and control (GRANT/REVOKE)."),

        ("FUNDAMENTALS", "What is the difference between SQL and NoSQL?",
         "SQL databases are relational — data is structured in tables with predefined schemas and relationships enforced by keys. NoSQL databases are non-relational — they store data as documents (MongoDB), key-value pairs (Redis), graphs (Neo4j), or column families (Cassandra). SQL is better for structured, transactional data; NoSQL for flexible or massive-scale unstructured data."),

        ("FUNDAMENTALS", "What is a primary key?",
         "A primary key is a column (or set of columns) that uniquely identifies each row in a table. It must be unique and cannot be NULL. Every table should have one. Examples: customer_id, order_id, employee_id."),

        ("FUNDAMENTALS", "What is a foreign key?",
         "A foreign key is a column in one table that references the primary key in another table. It enforces referential integrity — you cannot insert a foreign key value that doesn't exist in the referenced table. Example: orders.customer_id references customers.customer_id."),

        ("FUNDAMENTALS", "What is referential integrity?",
         "Referential integrity ensures that foreign key values always correspond to existing primary key values in the referenced table. You cannot have an order that references a non-existent customer. Databases enforce this via foreign key constraints."),

        ("JOINS", "What is the difference between INNER JOIN and LEFT JOIN?",
         "INNER JOIN returns only rows that have a match in BOTH tables. LEFT JOIN returns ALL rows from the left table — whether or not there is a match in the right table — with NULLs for right-table columns where no match exists."),

        ("JOINS", "When would you use a LEFT JOIN instead of an INNER JOIN?",
         "Use LEFT JOIN when you want all rows from one table regardless of whether a match exists in the other. Example: 'Show all customers and their orders, even customers who haven't ordered yet.' With INNER JOIN, customers with no orders would be excluded."),

        ("JOINS", "What is a self join?",
         "A self join is when a table joins with itself. The classic use case is an employee table where each employee has a manager_id that references another employee's employee_id. You alias the same table twice: FROM employees e JOIN employees m ON e.manager_id = m.employee_id."),

        ("JOINS", "What is the difference between UNION and UNION ALL?",
         "Both combine results from two queries. UNION removes duplicate rows from the result. UNION ALL keeps all rows including duplicates and is faster (no deduplication step). Use UNION ALL unless you specifically need deduplication."),

        ("AGGREGATION", "What is the difference between WHERE and HAVING?",
         "WHERE filters individual rows before grouping. HAVING filters groups after GROUP BY has been applied. You cannot use aggregate functions in WHERE, but you can in HAVING. Example: WHERE salary > 1000000 (row filter); HAVING AVG(salary) > 1000000 (group filter)."),

        ("AGGREGATION", "What does COUNT(*) vs COUNT(column) return?",
         "COUNT(*) counts all rows including those with NULL values. COUNT(column) counts only non-NULL values in that column. COUNT(DISTINCT column) counts unique non-NULL values. They can return different results if the column has NULLs."),

        ("AGGREGATION", "What is GROUP BY used for?",
         "GROUP BY aggregates rows with identical values in specified columns into summary rows. Combined with aggregate functions (COUNT, SUM, AVG, MIN, MAX), it lets you calculate per-group statistics. Every non-aggregated column in SELECT must appear in GROUP BY."),

        ("PERFORMANCE", "What is an index and why does it matter?",
         "An index is a data structure (typically a B-tree) that speeds up data retrieval. Like a book's index, it lets the database find rows without scanning the entire table. Without an index on a WHERE clause column, the database does a full table scan. Indexes trade faster reads for slower writes (INSERT/UPDATE) and extra storage."),

        ("PERFORMANCE", "What does EXPLAIN ANALYZE do?",
         "EXPLAIN ANALYZE shows the query execution plan along with actual timing statistics. It reveals what operations the database performed (seq scan, index scan, hash join, etc.), how many rows were processed, and where time was spent. It's the primary tool for diagnosing slow queries."),

        ("PERFORMANCE", "What is a covering index?",
         "A covering index includes all the columns a query needs, so the database can answer the query from the index alone without accessing the main table (the heap). Example: an index on (customer_id, order_date, total_amount) covers SELECT total_amount WHERE customer_id = X ORDER BY order_date."),

        ("ADVANCED", "What are window functions?",
         "Window functions perform calculations across a set of rows related to the current row, without collapsing them like GROUP BY does. They use OVER() to define the window. Examples: ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, SUM() OVER(), AVG() OVER(). They're essential for running totals, rankings, and period-over-period comparisons."),

        ("ADVANCED", "What is the difference between RANK and DENSE_RANK?",
         "When there are ties, RANK skips subsequent numbers (1, 2, 2, 4, 5 — skips 3). DENSE_RANK does not skip (1, 2, 2, 3, 4 — no gap). Use DENSE_RANK when you want consecutive ranks despite ties."),

        ("ADVANCED", "What is a CTE (Common Table Expression)?",
         "A CTE (WITH clause) gives a name to a subquery, making complex queries more readable and reusable. Unlike subqueries, CTEs can be referenced multiple times in the same query. Recursive CTEs can traverse hierarchical data (trees, org charts, graphs)."),

        ("ADVANCED", "What are the ACID properties?",
         "Atomicity (transaction is all-or-nothing), Consistency (db stays in valid state before and after), Isolation (concurrent transactions don't interfere), Durability (committed transactions survive system failures). These ensure database reliability especially in concurrent, multi-user environments."),

        ("ADVANCED", "What is a transaction and why use one?",
         "A transaction is a sequence of SQL operations treated as a single unit. Either ALL operations succeed (COMMIT) or ALL are reversed (ROLLBACK). Example: a bank transfer must debit one account AND credit another — if either fails, both should be reversed. Syntax: BEGIN; ... COMMIT; or ROLLBACK;"),

        ("DATA TYPES", "Why should you store phone numbers as TEXT, not INTEGER?",
         "Phone numbers can start with 0 (leading zeros are lost in integers), may contain + signs, dashes, or spaces, and aren't used for arithmetic. Storing as TEXT (VARCHAR) preserves the format and prevents silent data loss."),

        ("DATA TYPES", "What is the difference between CHAR(n) and VARCHAR(n)?",
         "CHAR(n) stores exactly n characters, padding with spaces if shorter. VARCHAR(n) stores up to n characters without padding. VARCHAR is more storage-efficient for variable-length data. CHAR is slightly faster for fixed-length data like country codes (2 chars) or status codes."),

        ("CLEANING", "How do you find duplicate rows in a table?",
         "Use GROUP BY on the columns that define dupliceness, then HAVING COUNT(*) > 1. Example: SELECT email, COUNT(*) FROM customers GROUP BY email HAVING COUNT(*) > 1. To see the full duplicate rows, join back to the original table or use a window function: ROW_NUMBER() OVER (PARTITION BY email ORDER BY id)."),

        ("DESIGN", "What is normalization?",
         "Normalization is organizing a database to reduce redundancy and improve data integrity. First Normal Form (1NF): eliminate repeating groups. Second Normal Form (2NF): all non-key columns depend on the full primary key. Third Normal Form (3NF): no transitive dependencies. Higher forms exist but 3NF is standard for OLTP."),

        ("DESIGN", "What is the difference between a star schema and a snowflake schema?",
         "Both are data warehouse patterns. A star schema has a central fact table connected directly to dimension tables (simple, faster queries). A snowflake schema normalizes the dimension tables further into sub-dimensions (less redundancy, more complex joins). Star is more common in analytics due to query simplicity."),
    ]

    categories = {}
    for cat, q, a in questions:
        if cat not in categories:
            categories[cat] = []
        categories[cat].append((q, a))

    for cat, qa_list in categories.items():
        story.append(Paragraph(cat, s['h1']))
        story.append(HRFlowable(width="100%", thickness=1.5, color=ORANGE, spaceAfter=8))

        for i, (q, a) in enumerate(qa_list, 1):
            q_block = Table([[
                Paragraph(f'Q: {q}', ParagraphStyle('q',
                    fontSize=11, fontName='Helvetica-Bold',
                    textColor=WHITE, leading=15))
            ]], colWidths=[16*cm])
            q_block.setStyle(TableStyle([
                ('BACKGROUND', (0,0), (-1,-1), MEDIUM_BLUE),
                ('LEFTPADDING', (0,0), (-1,-1), 10),
                ('TOPPADDING', (0,0), (-1,-1), 8),
                ('BOTTOMPADDING', (0,0), (-1,-1), 8),
            ]))

            a_block = Table([[
                Paragraph(a, s['body'])
            ]], colWidths=[16*cm])
            a_block.setStyle(TableStyle([
                ('BACKGROUND', (0,0), (-1,-1), LIGHT_BLUE),
                ('LEFTPADDING', (0,0), (-1,-1), 10),
                ('RIGHTPADDING', (0,0), (-1,-1), 10),
                ('TOPPADDING', (0,0), (-1,-1), 8),
                ('BOTTOMPADDING', (0,0), (-1,-1), 8),
                ('BOX', (0,0), (-1,-1), 0.5, MEDIUM_BLUE),
            ]))

            story.append(KeepTogether([q_block, a_block, Spacer(1, 0.3*cm)]))

        story.append(Spacer(1, 0.3*cm))

    story.append(HRFlowable(width="100%", thickness=0.5, color=ORANGE))
    story.append(Paragraph(
        'SQL Made Simple by Paul Sentongo  |  Full interview chapter: 29-interview-preparation/',
        s['footer']))

    doc.build(story)
    print(f"  ✅ Created: {path}")
    return path


# ══════════════════════════════════════════════════════════════
# PDF 5: MAIN LEARNING GUIDE OVERVIEW
# ══════════════════════════════════════════════════════════════
def build_main_guide():
    path = f"{OUTPUT_DIR}/sql-made-simple-guide.pdf"
    doc = SimpleDocTemplate(path, pagesize=A4,
        leftMargin=1.8*cm, rightMargin=1.8*cm,
        topMargin=2*cm, bottomMargin=2*cm)
    s = make_styles()
    story = []

    # ── Beautiful Cover ──
    title_table = Table([
        [Paragraph('SQL Made Simple', s['cover_title'])],
        [Paragraph('From Zero to Advanced Data Engineering', s['cover_subtitle'])],
        [Paragraph(' ', s['body'])],
        [Paragraph('A Complete Learning Repository', s['cover_subtitle'])],
        [Paragraph('Author: Paul Sentongo', s['cover_author'])],
        [Paragraph('github.com/paulsentongo/sql-made-simple', s['cover_author'])],
    ], colWidths=[17*cm])
    title_table.setStyle(TableStyle([
        ('BACKGROUND',    (0,0),(-1,-1), DARK_BLUE),
        ('TOPPADDING',    (0,0),(-1,-1), 10),
        ('BOTTOMPADDING', (0,0),(-1,-1), 10),
    ]))
    story.append(title_table)
    story.append(Spacer(1, 0.6*cm))

    # ── Mission Statement ──
    story.append(Paragraph('About This Repository', s['h1']))
    story.append(Paragraph(
        'SQL Made Simple is a complete, open-source SQL learning repository designed to take you '
        'from absolute beginner to advanced data engineering professional. Every chapter uses '
        'real-world analogies, practical examples from East African and global business contexts, '
        'hands-on exercises, and full solutions.',
        s['body']))
    story.append(Spacer(1, 0.3*cm))
    story.append(info_box(
        'Everything is free and open source. Clone the repository, run the datasets locally, '
        'and work through chapters at your own pace.',
        s, 'note'))
    story.append(Spacer(1, 0.4*cm))

    # ── Curriculum Table ──
    story.append(Paragraph('Complete Curriculum — 30 Chapters', s['h1']))

    chapters = [
        ('00', 'Getting Started', 'Beginner', 'SQL overview, setup, first query'),
        ('01', 'Database Fundamentals', 'Beginner', 'Tables, keys, data types, ER diagrams'),
        ('02', 'Basic SQL', 'Beginner', 'SELECT, INSERT, UPDATE, DELETE, WHERE'),
        ('03', 'Filtering & Sorting', 'Beginner', 'WHERE deep dive, LIKE, IN, BETWEEN, ORDER BY'),
        ('04', 'Aggregation & Grouping', 'Beginner', 'COUNT, SUM, AVG, GROUP BY, HAVING'),
        ('05', 'Joins Made Simple', 'Intermediate', 'INNER, LEFT, RIGHT, FULL, CROSS, SELF JOINs'),
        ('06', 'Subqueries & CTEs', 'Intermediate', 'Nested queries, WITH clause, recursive CTEs'),
        ('07', 'Window Functions', 'Intermediate', 'ROW_NUMBER, RANK, LAG, LEAD, running totals'),
        ('08', 'Data Cleaning with SQL', 'Intermediate', 'NULLs, duplicates, text standardisation'),
        ('09', 'SQL for Analytics', 'Intermediate', 'Business KPIs, cohort, funnel, pivot analysis'),
        ('10', 'SQL for Data Engineering', 'Advanced', 'ETL, pipelines, star schema, dbt-style'),
        ('11', 'SQL for Web Applications', 'Advanced', 'CRUD, auth, FastAPI, migrations, pooling'),
        ('12', 'Database Design', 'Advanced', 'Schema design, normalisation, ER diagrams'),
        ('13', 'Normalisation', 'Advanced', '1NF, 2NF, 3NF, BCNF, denormalisation'),
        ('14', 'Indexes & Performance', 'Advanced', 'B-tree, covering, composite, index bloat'),
        ('15', 'Query Optimisation', 'Advanced', 'EXPLAIN ANALYZE, slow queries, best practices'),
        ('16', 'Memory Optimisation', 'Advanced', 'Spills, pagination, temp tables, batch loads'),
        ('17', 'Transactions & ACID', 'Advanced', 'ACID, isolation levels, locks, deadlocks'),
        ('18', 'Stored Procedures & Functions', 'Advanced', 'Procedures, UDFs, triggers, PL/pgSQL'),
        ('19', 'Views & Materialized Views', 'Advanced', 'Views, materialized views, refresh strategies'),
        ('20', 'Partitioning & Sharding', 'Advanced', 'Range, list, hash partitioning, sharding'),
        ('21', 'Security & Permissions', 'Advanced', 'GRANT, REVOKE, roles, SQL injection defense'),
        ('22', 'SQL with Python', 'Professional', 'sqlite3, psycopg2, SQLAlchemy, ETL'),
        ('23', 'SQL with Pandas', 'Professional', 'read_sql, to_sql, DataFrame operations'),
        ('24', 'SQL with APIs', 'Professional', 'FastAPI + PostgreSQL, REST endpoints'),
        ('25', 'SQL for BI & Dashboards', 'Professional', 'Reporting, KPIs, pivot tables, Superset'),
        ('26', 'SQL Variants Comparison', 'Professional', 'PG vs MySQL vs SQLite vs BigQuery...'),
        ('27', 'Database Engines Comparison', 'Professional', 'Relational vs NoSQL vs columnar vs graph'),
        ('28', 'Cloud Databases', 'Professional', 'BigQuery, Snowflake, Redshift, Aurora'),
        ('29', 'Interview Preparation', 'Career', '100+ questions, patterns, company tips'),
        ('30', 'Capstone Projects', 'Career', '5 portfolio-grade end-to-end projects'),
    ]

    level_colors = {
        'Beginner': colors.HexColor('#e8f5e9'),
        'Intermediate': colors.HexColor('#e3f2fd'),
        'Advanced': colors.HexColor('#fff3e0'),
        'Professional': colors.HexColor('#f3e5f5'),
        'Career': colors.HexColor('#fce4ec'),
    }

    for ch_num, ch_name, level, desc in chapters:
        bg = level_colors.get(level, WHITE)
        row_data = [[
            Paragraph(f'<b>{ch_num}</b>', ParagraphStyle('cn', fontSize=9, fontName='Helvetica-Bold', textColor=DARK_BLUE, alignment=TA_CENTER)),
            Paragraph(f'<b>{ch_name}</b><br/><font size="8" color="grey">{desc}</font>',
                      ParagraphStyle('cn2', fontSize=9, fontName='Helvetica', leading=13)),
            Paragraph(level, ParagraphStyle('lv', fontSize=8, fontName='Helvetica-Bold',
                textColor={'Beginner': GREEN, 'Intermediate': MEDIUM_BLUE,
                           'Advanced': ORANGE, 'Professional': colors.HexColor('#6a1b9a'),
                           'Career': RED}.get(level, DARK_GREY), alignment=TA_CENTER)),
        ]]
        t = Table(row_data, colWidths=[1.2*cm, 12.3*cm, 2.5*cm])
        t.setStyle(TableStyle([
            ('BACKGROUND',   (0,0),(-1,-1), bg),
            ('LEFTPADDING',  (0,0),(-1,-1), 6),
            ('RIGHTPADDING', (0,0),(-1,-1), 6),
            ('TOPPADDING',   (0,0),(-1,-1), 5),
            ('BOTTOMPADDING',(0,0),(-1,-1), 5),
            ('BOX',          (0,0),(-1,-1), 0.3, colors.HexColor('#e0e0e0')),
            ('VALIGN',       (0,0),(-1,-1), 'MIDDLE'),
        ]))
        story.append(t)

    story.append(Spacer(1, 0.5*cm))

    # ── Datasets ──
    story.append(Paragraph('Included Datasets', s['h1']))
    headers = ['Dataset', 'Domain', 'Tables', 'Key Business Questions']
    rows = [
        ['Retail Store (Sentongo Mart)', 'Retail / FMCG', '6', 'Top products, customer LTV, store revenue'],
        ['Hospital (Kampala General)', 'Healthcare', '6', 'No-show rates, patient frequency, revenue'],
        ['EastAfrica Bank', 'Banking', '5', 'Fraud detection, transaction patterns'],
        ['School System', 'Education', '5', 'At-risk students, grade distributions'],
        ['E-commerce', 'Online Retail', '9', 'Cart abandonment, campaign ROI'],
        ['Agriculture', 'Farming', '6', 'Crop yield, seasonal trends'],
        ['Transport / Logistics', 'Logistics', '7', 'Route delays, driver performance'],
        ['HR System', 'Human Resources', '6', 'Turnover, performance reviews'],
        ['Public Health', 'Health Analytics', '5', 'Disease spread, vaccination rates'],
    ]
    story.append(data_table(headers, rows, s,
        col_widths=[4.5*cm, 3*cm, 2*cm, 6.5*cm]))
    story.append(Spacer(1, 0.4*cm))

    # ── Quick Start ──
    story.append(Paragraph('Quick Start', s['h1']))
    story.append(code_block([
        "# 1. Clone the repository",
        "git clone https://github.com/paulsentongo/sql-made-simple.git",
        "cd sql-made-simple",
        "",
        "# 2. Set up PostgreSQL database",
        "createdb sql_made_simple",
        "psql sql_made_simple < datasets/retail_store/create_tables_postgres.sql",
        "psql sql_made_simple < datasets/retail_store/insert_data_postgres.sql",
        "",
        "# 3. Or use SQLite (simpler, no server)",
        "sqlite3 retail.db < datasets/retail_store/create_tables_sqlite.sql",
        "",
        "# 4. Or use Docker (everything pre-configured)",
        "docker-compose up -d",
        "# Then open http://localhost:5050 for pgAdmin",
        "",
        "# 5. Install Python dependencies",
        "pip install -r requirements.txt",
        "python python-integration/sqlite_with_python/quickstart.py",
    ], s))
    story.append(Spacer(1, 0.4*cm))

    # ── Recommended Path ──
    story.append(Paragraph('Recommended Learning Path', s['h1']))
    headers = ['Timeline', 'Chapters', 'Focus']
    rows = [
        ['Week 1-2', '00-04', 'Setup, fundamentals, basic SQL, filtering, aggregation'],
        ['Week 3-4', '05-08', 'JOINs, subqueries, CTEs, window functions, data cleaning'],
        ['Week 5-6', '09-11', 'Analytics, data engineering, web applications'],
        ['Week 7-8', '12-16', 'Database design, normalization, indexes, query optimization'],
        ['Week 9-10', '17-21', 'Transactions, procedures, views, partitioning, security'],
        ['Week 11', '22-24', 'Python integration: SQLite, PostgreSQL, FastAPI'],
        ['Week 12', '25-28', 'BI, SQL variants, database engines, cloud'],
        ['Week 13', '29', 'Interview preparation and practice'],
        ['Week 14+', '30', 'Build capstone projects for your portfolio'],
    ]
    story.append(data_table(headers, rows, s, col_widths=[2.5*cm, 2*cm, 11.5*cm]))

    story.append(Spacer(1, 0.5*cm))
    story.append(HRFlowable(width="100%", thickness=1, color=DARK_BLUE))
    story.append(Spacer(1, 0.2*cm))
    story.append(Paragraph(
        '"Data is the new soil. SQL is how you cultivate it." — Paul Sentongo',
        ParagraphStyle('quote', fontSize=11, fontName='Helvetica-BoldOblique',
            textColor=MEDIUM_BLUE, alignment=TA_CENTER)))
    story.append(Spacer(1, 0.2*cm))
    story.append(Paragraph(
        'SQL Made Simple  |  Paul Sentongo  |  github.com/paulsentongo/sql-made-simple',
        s['footer']))

    doc.build(story)
    print(f"  ✅ Created: {path}")
    return path


# ══════════════════════════════════════════════════════════════
# MAIN
# ══════════════════════════════════════════════════════════════
if __name__ == "__main__":
    print("\n🔧 SQL Made Simple — Generating PDFs...")
    print("=" * 55)

    paths = []
    paths.append(build_main_guide())
    paths.append(build_beginner_cheat_sheet())
    paths.append(build_intermediate_cheat_sheet())
    paths.append(build_joins_guide())
    paths.append(build_interview_guide())

    print("\n" + "=" * 55)
    print(f"✅ All {len(paths)} PDFs generated successfully!")
    print(f"📁 Output directory: {OUTPUT_DIR}")
    for p in paths:
        size = os.path.getsize(p) / 1024
        print(f"   📄 {os.path.basename(p)} ({size:.0f} KB)")
