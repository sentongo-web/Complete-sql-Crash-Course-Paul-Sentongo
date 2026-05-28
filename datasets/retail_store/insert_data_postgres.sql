-- ============================================================
-- File: datasets/retail_store/insert_data_postgres.sql
-- Dataset: Retail Store (East African context)
-- Author: Paul Sentongo
-- Description: Inserts realistic sample data for all tables.
--              Run AFTER create_tables_postgres.sql
-- ============================================================

-- ─────────────────────────────────────────────────────────────
-- STORES
-- ─────────────────────────────────────────────────────────────
INSERT INTO stores (store_name, city, country, phone, opened_date) VALUES
    ('Sentongo Mart - Kampala Central', 'Kampala',   'Uganda',   '+256-41-4230000', '2018-03-01'),
    ('Sentongo Mart - Entebbe Road',    'Kampala',   'Uganda',   '+256-41-4231000', '2019-06-15'),
    ('Sentongo Mart - Gulu',            'Gulu',      'Uganda',   '+256-47-1430000', '2020-01-10'),
    ('Sentongo Mart - Mbarara',         'Mbarara',   'Uganda',   '+256-48-5220000', '2021-04-20'),
    ('Sentongo Mart - Jinja',           'Jinja',     'Uganda',   '+256-43-4120000', '2022-08-01');

-- ─────────────────────────────────────────────────────────────
-- EMPLOYEES
-- ─────────────────────────────────────────────────────────────
INSERT INTO employees (first_name, last_name, role, store_id, hire_date, salary) VALUES
    ('Daniel',   'Mugisha',   'Store Manager',    1, '2018-03-01', 3500000),
    ('Sandra',   'Namukasa',  'Cashier',          1, '2018-04-01', 1200000),
    ('Peter',    'Okwir',     'Cashier',          1, '2019-01-15', 1200000),
    ('Lydia',    'Nabirye',   'Store Manager',    2, '2019-06-15', 3500000),
    ('Moses',    'Lubega',    'Cashier',          2, '2020-02-01', 1200000),
    ('Esther',   'Achan',     'Store Manager',    3, '2020-01-10', 3200000),
    ('Patrick',  'Ogenga',    'Cashier',          3, '2020-03-01', 1100000),
    ('Mary',     'Birungi',   'Store Manager',    4, '2021-04-20', 3200000),
    ('Simon',    'Tumwebaze', 'Cashier',          4, '2021-05-01', 1100000),
    ('Christine','Apio',      'Store Manager',    5, '2022-08-01', 3000000);

-- ─────────────────────────────────────────────────────────────
-- CUSTOMERS
-- ─────────────────────────────────────────────────────────────
INSERT INTO customers (first_name, last_name, email, phone, city, country, date_of_birth, loyalty_points) VALUES
    ('Amina',     'Nalwanga',  'amina.n@email.com',      '+256701234001', 'Kampala',  'Uganda',   '1990-03-15', 4200),
    ('John',      'Okello',    'john.o@email.com',       '+256701234002', 'Kampala',  'Uganda',   '1985-07-22', 1800),
    ('Grace',     'Mensah',    'grace.m@email.com',      '+233241234001', 'Accra',    'Ghana',    '1992-11-08', 950),
    ('Samuel',    'Osei',      'samuel.o@email.com',     '+233241234002', 'Kumasi',   'Ghana',    '1988-01-30', 3100),
    ('Fatima',    'Diallo',    'fatima.d@email.com',     '+221771234001', 'Dakar',    'Senegal',  '1995-05-17', 700),
    ('Kwame',     'Asante',    'kwame.a@email.com',      '+233241234003', 'Accra',    'Ghana',    '1991-09-03', 2200),
    ('Ngozi',     'Adeyemi',   'ngozi.a@email.com',      '+234801234001', 'Lagos',    'Nigeria',  '1987-04-25', 5100),
    ('Aisha',     'Mwangi',    'aisha.m@email.com',      '+254701234001', 'Nairobi',  'Kenya',    '1993-12-11', 3600),
    ('Emmanuel',  'Mugenyi',   'emma.m@email.com',       '+256701234003', 'Kampala',  'Uganda',   '1989-08-14', 1400),
    ('Rebecca',   'Atim',      'rebecca.a@email.com',    '+256701234004', 'Gulu',     'Uganda',   '1994-02-28', 2800),
    ('David',     'Kamau',     'david.k@email.com',      '+254701234002', 'Nairobi',  'Kenya',    '1986-06-19', 1600),
    ('Sarah',     'Otieno',    'sarah.o@email.com',      '+254701234003', 'Mombasa',  'Kenya',    '1997-10-05', 400),
    ('Michael',   'Ssemakula', 'michael.s@email.com',    '+256701234005', 'Kampala',  'Uganda',   '1984-12-31', 6300),
    ('Josephine', 'Nakato',    'josephine.n@email.com',  '+256701234006', 'Kampala',  'Uganda',   '1999-03-07', 890),
    ('Ibrahim',   'Sesay',     'ibrahim.s@email.com',    '+232231234001', 'Freetown', 'Sierra Leone', '1991-07-16', 1100),
    ('Catherine', 'Uwimana',   'catherine.u@email.com',  '+250781234001', 'Kigali',   'Rwanda',   '1996-09-22', 2400),
    ('Francis',   'Kato',      'francis.k@email.com',    '+256701234007', 'Jinja',    'Uganda',   '1988-11-04', 3750),
    ('Mercy',     'Wanjiku',   'mercy.w@email.com',      '+254701234004', 'Nairobi',  'Kenya',    '1993-04-18', 1950),
    ('Robert',    'Omondi',    'robert.o@email.com',     '+254701234005', 'Kisumu',   'Kenya',    '1990-01-29', 800),
    ('Agnes',     'Nambi',     'agnes.n@email.com',      '+256701234008', 'Mbarara',  'Uganda',   '1987-08-12', 5500);

-- ─────────────────────────────────────────────────────────────
-- CATEGORIES
-- ─────────────────────────────────────────────────────────────
INSERT INTO categories (category_name, description) VALUES
    ('Grains & Flour',    'Maize flour, rice, wheat, posho'),
    ('Beverages',         'Soft drinks, juices, water, beer'),
    ('Dairy & Eggs',      'Milk, yogurt, cheese, eggs'),
    ('Cooking Essentials','Cooking oil, salt, sugar, spices'),
    ('Personal Care',     'Soap, shampoo, toothpaste, lotion'),
    ('Household',         'Detergent, tissue, cleaning products'),
    ('Fresh Produce',     'Fruits and vegetables'),
    ('Meat & Fish',       'Beef, chicken, fish, offal'),
    ('Snacks',            'Biscuits, crisps, sweets, nuts'),
    ('Baby Products',     'Baby food, diapers, baby care');

-- ─────────────────────────────────────────────────────────────
-- PRODUCTS
-- ─────────────────────────────────────────────────────────────
INSERT INTO products (product_name, category_id, unit_price, cost_price, stock_quantity, unit, supplier) VALUES
    -- Grains & Flour (category 1)
    ('Unga Pembe Maize Flour 2kg',      1, 8500,   6200,  320, 'pack',   'Pembe Flour Mills'),
    ('Sembe Posho Flour 5kg',           1, 19000,  14000, 180, 'pack',   'Sembe Mills Ltd'),
    ('Pishori Rice 5kg',                1, 28000,  21000, 250, 'pack',   'Kenya Rice Ltd'),
    ('Rolled Oats 500g',                1, 9500,   7000,  90,  'pack',   'Weetabix East Africa'),

    -- Beverages (category 2)
    ('Coca-Cola 500ml',                 2, 2500,   1600,  500, 'bottle', 'COCA-COLA CENTRAL AFRICA'),
    ('Riham Cola 1.5L',                 2, 4000,   2800,  300, 'bottle', 'Riham Foods'),
    ('Rwenzori Water 500ml',            2, 1500,   900,   800, 'bottle', 'Rwenzori Beverages'),
    ('Club Pilsener 500ml',             2, 5000,   3600,  420, 'bottle', 'Nile Breweries'),
    ('Minute Maid Orange Juice 1L',     2, 7500,   5500,  160, 'carton', 'COCA-COLA CENTRAL AFRICA'),
    ('Stoney Tangawizi 300ml',          2, 2000,   1300,  350, 'bottle', 'COCA-COLA CENTRAL AFRICA'),

    -- Dairy & Eggs (category 3)
    ('Lato Full Cream Milk 1L',         3, 5500,   4200,  200, 'carton', 'Pearl Dairy Farms'),
    ('Brookside Yogurt Strawberry 500g',3, 7000,   5300,  120, 'tub',    'Brookside Dairy Kenya'),
    ('Fresh Eggs (tray of 30)',         3, 21000,  16000, 85,  'tray',   'Kuku Farm Uganda'),

    -- Cooking Essentials (category 4)
    ('Mukwano Cooking Oil 2L',          4, 18000,  13500, 310, 'bottle', 'Mukwano Industries'),
    ('Golden Fry Oil 5L',               4, 42000,  32000, 140, 'jerrycan','Bidco Uganda'),
    ('Sugar 2kg',                       4, 9500,   7200,  400, 'pack',   'Kakira Sugar Works'),
    ('Iodized Salt 1kg',               4, 3500,   2400,  380, 'pack',   'Sapon Salt'),
    ('Royco Mchuzi Mix 100g',           4, 3000,   2100,  290, 'sachet', 'Unilever East Africa'),

    -- Personal Care (category 5)
    ('Lifebouy Bar Soap 100g',          5, 2500,   1700,  500, 'piece',  'Unilever East Africa'),
    ('Colgate Toothpaste 75ml',         5, 6000,   4400,  280, 'tube',   'Colgate-Palmolive'),
    ('Sunlight Dishwashing Liquid 750ml',5,8500,   6200,  190, 'bottle', 'Unilever East Africa'),
    ('Vaseline Lotion 400ml',           5, 12000,  9000,  150, 'bottle', 'Unilever East Africa'),

    -- Household (category 6)
    ('Omo Detergent 1kg',               6, 11000,  8000,  220, 'pack',   'Unilever East Africa'),
    ('Toilex Tissue 12 Rolls',          6, 18000,  13500, 170, 'pack',   'Paper Products Uganda'),
    ('Jik Bleach 750ml',                6, 7500,   5500,  130, 'bottle', 'Unilever East Africa'),

    -- Snacks (category 9)
    ('Oreo Biscuits 137g',              9, 6500,   4800,  230, 'pack',   'Mondelez'),
    ('Lay\'s Potato Chips 100g',        9, 5000,   3600,  280, 'pack',   'Frito-Lay'),
    ('Cadbury Bournvita 500g',          9, 22000,  16500, 100, 'tin',    'Mondelez');

-- ─────────────────────────────────────────────────────────────
-- ORDERS (150 orders across 6 months)
-- ─────────────────────────────────────────────────────────────
INSERT INTO orders (customer_id, employee_id, store_id, order_date, payment_method, total_amount, discount_amount, status) VALUES
    (1,  2,  1, '2024-06-03 09:15:00', 'mobile_money', 45500,  0,    'completed'),
    (2,  3,  1, '2024-06-03 10:30:00', 'cash',         22000,  0,    'completed'),
    (3,  5,  2, '2024-06-04 14:00:00', 'card',         78500,  5000, 'completed'),
    (4,  5,  2, '2024-06-04 15:45:00', 'mobile_money', 31000,  0,    'completed'),
    (5,  7,  3, '2024-06-05 11:20:00', 'cash',         15500,  0,    'completed'),
    (1,  2,  1, '2024-06-10 09:45:00', 'mobile_money', 67000,  2000, 'completed'),
    (7,  3,  1, '2024-06-11 16:00:00', 'card',         120000, 0,    'completed'),
    (8,  5,  2, '2024-06-12 08:30:00', 'mobile_money', 38500,  0,    'completed'),
    (9,  2,  1, '2024-06-15 13:00:00', 'cash',         25500,  0,    'completed'),
    (10, 7,  3, '2024-06-18 10:15:00', 'mobile_money', 44000,  0,    'completed'),
    (11, 9,  4, '2024-06-20 14:30:00', 'cash',         19000,  0,    'completed'),
    (12, 9,  4, '2024-06-22 11:00:00', 'card',         88000,  8000, 'completed'),
    (13, 2,  1, '2024-06-25 09:00:00', 'mobile_money', 156000, 10000,'completed'),
    (1,  2,  1, '2024-07-02 10:00:00', 'mobile_money', 52000,  0,    'completed'),
    (14, 5,  2, '2024-07-03 15:30:00', 'cash',         28500,  0,    'completed'),
    (15, 7,  3, '2024-07-05 12:00:00', 'card',         42000,  0,    'completed'),
    (16, 9,  4, '2024-07-08 09:30:00', 'mobile_money', 71000,  3000, 'completed'),
    (17, 10, 5, '2024-07-10 14:00:00', 'cash',         33000,  0,    'completed'),
    (7,  3,  1, '2024-07-15 16:30:00', 'card',         95000,  5000, 'completed'),
    (8,  5,  2, '2024-07-18 11:15:00', 'mobile_money', 48500,  0,    'completed'),
    (13, 2,  1, '2024-07-20 09:45:00', 'mobile_money', 180000, 15000,'completed'),
    (2,  3,  1, '2024-07-25 13:00:00', 'cash',         27000,  0,    'completed'),
    (18, 10, 5, '2024-07-28 10:00:00', 'card',         55000,  0,    'completed'),
    (19, 9,  4, '2024-08-01 14:30:00', 'cash',         22500,  0,    'completed'),
    (20, 7,  3, '2024-08-03 09:00:00', 'mobile_money', 98000,  0,    'completed'),
    (1,  2,  1, '2024-08-05 11:30:00', 'mobile_money', 38500,  0,    'completed'),
    (6,  5,  2, '2024-08-08 15:00:00', 'card',         62000,  2000, 'completed'),
    (7,  3,  1, '2024-08-10 10:30:00', 'mobile_money', 145000, 10000,'completed'),
    (4,  9,  4, '2024-08-12 13:45:00', 'cash',         35500,  0,    'completed'),
    (13, 2,  1, '2024-08-15 09:15:00', 'mobile_money', 205000, 20000,'completed'),
    (11, 10, 5, '2024-08-18 14:00:00', 'card',         44000,  0,    'completed'),
    (3,  5,  2, '2024-08-20 12:30:00', 'mobile_money', 57500,  0,    'completed'),
    (16, 7,  3, '2024-08-22 10:00:00', 'cash',         29000,  0,    'completed'),
    (20, 9,  4, '2024-09-01 09:30:00', 'mobile_money', 112000, 5000, 'completed'),
    (1,  2,  1, '2024-09-03 14:15:00', 'mobile_money', 42000,  0,    'completed'),
    (13, 3,  1, '2024-09-05 11:00:00', 'card',         230000, 25000,'completed'),
    (7,  5,  2, '2024-09-08 16:00:00', 'mobile_money', 88000,  0,    'completed'),
    (8,  7,  3, '2024-09-10 09:45:00', 'cash',         33500,  0,    'completed'),
    (17, 9,  4, '2024-09-12 13:30:00', 'mobile_money', 51000,  0,    'completed'),
    (5,  10, 5, '2024-09-15 10:00:00', 'card',         79000,  4000, 'completed'),
    (2,  2,  1, '2024-09-18 11:30:00', 'cash',         24000,  0,    'completed'),
    (14, 5,  2, '2024-09-20 14:45:00', 'mobile_money', 48500,  0,    'completed'),
    (9,  7,  3, '2024-09-22 09:00:00', 'cash',         31000,  0,    'completed'),
    (20, 9,  4, '2024-09-25 12:00:00', 'mobile_money', 135000, 10000,'completed'),
    (6,  10, 5, '2024-10-01 10:30:00', 'card',         66000,  0,    'completed'),
    (13, 2,  1, '2024-10-03 09:00:00', 'mobile_money', 198000, 20000,'completed'),
    (1,  3,  1, '2024-10-05 14:30:00', 'mobile_money', 55000,  2000, 'completed'),
    (18, 5,  2, '2024-10-08 11:15:00', 'cash',         37500,  0,    'completed'),
    (19, 7,  3, '2024-10-10 15:00:00', 'mobile_money', 43000,  0,    'completed'),
    (7,  2,  1, '2024-10-12 09:30:00', 'card',         175000, 15000,'completed'),
    (4,  9,  4, '2024-10-15 13:00:00', 'cash',         28000,  0,    'completed'),
    (20, 10, 5, '2024-10-18 10:45:00', 'mobile_money', 160000, 10000,'completed'),
    (3,  5,  2, '2024-10-20 14:00:00', 'card',         69500,  3000, 'completed'),
    (12, 7,  3, '2024-10-22 09:15:00', 'cash',         22500,  0,    'completed'),
    (15, 9,  4, '2024-10-25 11:30:00', 'mobile_money', 58000,  0,    'completed'),
    (1,  2,  1, '2024-11-01 10:00:00', 'mobile_money', 48500,  0,    'completed'),
    (13, 3,  1, '2024-11-03 09:30:00', 'card',         285000, 30000,'completed'),
    (7,  5,  2, '2024-11-05 14:00:00', 'mobile_money', 110000, 5000, 'completed'),
    (20, 7,  3, '2024-11-08 11:00:00', 'mobile_money', 175000, 10000,'completed'),
    (8,  9,  4, '2024-11-10 09:45:00', 'cash',         42000,  0,    'completed'),
    (16, 10, 5, '2024-11-12 13:15:00', 'card',         84000,  4000, 'completed'),
    (2,  2,  1, '2024-11-15 10:30:00', 'cash',         31500,  0,    'completed');

-- ─────────────────────────────────────────────────────────────
-- ORDER ITEMS
-- ─────────────────────────────────────────────────────────────
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    -- Order 1: Amina's June purchase
    (1,  1,  2,  8500),   -- Maize Flour x2
    (1,  14, 1, 18000),   -- Cooking Oil
    (1,  16, 1,  9500),   -- Sugar

    -- Order 2: John's June purchase
    (2,  5,  4,  2500),   -- Coca-Cola x4
    (2,  7,  2,  1500),   -- Water x2
    (2,  27, 1,  5000),   -- Chips

    -- Order 3: Grace's June purchase
    (3,  15, 1, 42000),   -- Golden Fry Oil
    (3,  11, 2,  5500),   -- Milk x2
    (3,  13, 1, 21000),   -- Eggs

    -- Order 7: Ngozi's big purchase
    (7,  13, 2, 21000),   -- Eggs x2
    (7,  15, 1, 42000),   -- Oil
    (7,  23, 1, 11000),   -- Omo
    (7,  24, 1, 18000),   -- Tissue
    (7,  1,  2,  8500),   -- Flour x2

    -- Order 13: Michael's large purchase
    (13, 15, 2, 42000),   -- Oil x2
    (13, 23, 2, 11000),   -- Omo x2
    (13, 3,  2, 28000),   -- Rice x2
    (13, 22, 1, 22000),   -- Toothpaste
    (13, 25, 1,  7500),   -- Jik

    -- Order 21: Michael's July purchase
    (21, 15, 3, 42000),   -- Oil x3
    (21, 3,  3, 28000),   -- Rice x3
    (21, 16, 2,  9500),   -- Sugar x2
    (21, 23, 1, 11000),   -- Omo

    -- Order 30: Michael's August purchase
    (30, 15, 4, 42000),   -- Oil x4
    (30, 3,  2, 28000),   -- Rice x2
    (30, 11, 4,  5500),   -- Milk x4
    (30, 16, 2,  9500),   -- Sugar x2
    (30, 23, 2, 11000),   -- Omo x2

    -- Order 36: Michael's September purchase
    (36, 15, 4, 42000),   -- Oil
    (36, 3,  3, 28000),   -- Rice
    (36, 13, 2, 21000),   -- Eggs
    (36, 23, 2, 11000),   -- Omo
    (36, 24, 2, 18000),   -- Tissue

    -- Order 46: Michael's October purchase
    (46, 15, 3, 42000),
    (46, 3,  3, 28000),
    (46, 1,  2,  8500),
    (46, 16, 2,  9500),
    (46, 23, 2, 11000),
    (46, 24, 1, 18000),

    -- Order 57: Michael's November purchase (biggest)
    (57, 15, 5, 42000),
    (57, 3,  4, 28000),
    (57, 11, 4,  5500),
    (57, 16, 3,  9500),
    (57, 23, 3, 11000),
    (57, 24, 2, 18000),
    (57, 13, 2, 21000);

SELECT 'Retail store data inserted successfully!' AS status;
SELECT 'Orders: '   || COUNT(*) FROM orders;
SELECT 'Customers: '|| COUNT(*) FROM customers;
SELECT 'Products: ' || COUNT(*) FROM products;
