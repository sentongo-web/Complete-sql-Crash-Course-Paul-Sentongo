-- ============================================================
-- File: datasets/retail_store/insert_data_sqlite.sql
-- Run AFTER create_tables_sqlite.sql
-- Author: Paul Sentongo — SQL Made Simple
-- ============================================================

PRAGMA foreign_keys = ON;

INSERT INTO stores (store_name, city, country, phone, opened_date) VALUES
    ('Sentongo Mart - Kampala Central', 'Kampala',  'Uganda', '+256414001001', '2018-01-15'),
    ('Sentongo Mart - Nakasero',        'Kampala',  'Uganda', '+256414001002', '2019-06-01'),
    ('Sentongo Mart - Gulu',            'Gulu',     'Uganda', '+256471001003', '2020-03-20'),
    ('Sentongo Mart - Mbarara',         'Mbarara',  'Uganda', '+256485001004', '2021-09-01'),
    ('Sentongo Mart - Nairobi',         'Nairobi',  'Kenya',  '+254201001005', '2022-04-10');

INSERT INTO employees (store_id,first_name,last_name,role,salary,hire_date) VALUES
    (1,'Mugisha',   'Ronald',  'Store Manager',    2800000,'2018-01-15'),
    (1,'Nakawuki',  'Sarah',   'Sales Associate',  1200000,'2019-03-01'),
    (2,'Ssempala',  'David',   'Store Manager',    2600000,'2019-06-01'),
    (3,'Ogenga',    'Patrick', 'Store Manager',    2500000,'2020-03-20'),
    (4,'Tumusiime', 'Grace',   'Store Manager',    2500000,'2021-09-01'),
    (4,'Kyomuhendo','Esther',  'Sales Associate',  1100000,'2022-01-15'),
    (5,'Kamau',     'David',   'Store Manager',    85000,  '2022-04-10'),
    (2,'Atim',      'Rebecca', 'Cashier',          1150000,'2021-05-10'),
    (1,'Ssenoga',   'Francis', 'Cashier',          1150000,'2020-08-01'),
    (3,'Akello',    'Christine','Sales Associate', 1000000,'2021-11-15');

INSERT INTO customers
    (first_name,last_name,email,phone,city,country,date_of_birth,loyalty_points,created_at)
VALUES
    ('Amina',    'Nakayima', 'amina.n@email.com',  '+256702001001','Kampala','Uganda', '1990-03-15',4250,'2022-01-10'),
    ('John',     'Ssali',    'john.s@email.com',   '+256702001002','Wakiso', 'Uganda', '1985-07-22',1820,'2022-02-14'),
    ('Grace',    'Mensah',   'grace.m@email.com',  '+233241001003','Accra',  'Ghana',  '1992-11-08',3100,'2022-01-20'),
    ('Samuel',   'Kato',     'samuel.k@email.com', '+256702001004','Jinja',  'Uganda', '1980-01-30',850, '2022-03-05'),
    ('Fatuma',   'Diallo',   'fatuma.d@email.com', '+221771001006','Dakar',  'Senegal','1995-05-17',2640,'2022-04-15'),
    ('Agnes',    'Nambi',    'agnes.n@email.com',  '+256702001007','Mbarara','Uganda', '1987-08-12',1390,'2022-05-01'),
    ('David',    'Kamau',    'david.k@email.com',  '+254701001008','Nairobi','Kenya',  '1988-06-19',5200,'2022-01-25'),
    ('Michael',  'Ssemakula','michael.s@email.com','+256702001005','Kampala','Uganda', '1984-12-31',7800,'2022-02-08'),
    ('Rebecca',  'Atim',     'rebecca.a@email.com','+256702001009','Gulu',   'Uganda', '1994-02-28',620, '2022-06-12'),
    ('Francis',  'Kato',     'francis.k@email.com','+256702001010','Jinja',  'Uganda', '1988-11-04',1950,'2022-03-30'),
    ('Catherine','Uwimana',  'cat.u@email.com',    '+250781001011','Kigali', 'Rwanda', '1996-09-22',3350,'2022-07-04'),
    ('Patrick',  'Ogenga',   'patrick.o@email.com','+256702001014','Lira',   'Uganda', '1985-04-20',2100,'2022-08-18'),
    ('Josephine','Nakato',   'jo.n@email.com',     '+256702001013','Kampala','Uganda', '1999-03-07',480, '2022-09-01'),
    ('Mercy',    'Wanjiku',  'mercy.w@email.com',  '+254701001015','Nairobi','Kenya',  '1993-04-18',4600,'2022-05-20'),
    ('Ibrahim',  'Sesay',    'ibrahim.s@email.com','+232231001012','Freetown','Sierra Leone','1991-07-16',1100,'2022-10-10'),
    ('Lydia',    'Namutebi', 'lydia.n@email.com',  '+256702001017','Kampala','Uganda', '1992-11-04',2800,'2022-04-22'),
    ('Charles',  'Tumwine',  'charles.t@email.com','+256702001016','Kabale', 'Uganda', '1975-09-22',3600,'2022-06-30'),
    ('Doreen',   'Akello',   'doreen.a@email.com', '+256702001019','Soroti', 'Uganda', '2000-01-29',920, '2022-11-05'),
    ('Ronald',   'Byaruhanga','ron.b@email.com',   '+256702001018','Fort Portal','Uganda','1968-04-18',1660,'2022-07-15'),
    ('Harriet',  'Nansubuga', 'harriet.n@email.com','+256702001015','Kampala','Uganda', '1988-06-03',2250,'2022-12-01');

INSERT INTO categories (category_name, description) VALUES
    ('Beverages',         'Soft drinks, juices, water, energy drinks'),
    ('Grains & Cereals',  'Rice, maize flour, posho, wheat products'),
    ('Dairy & Eggs',      'Milk, yoghurt, cheese, eggs'),
    ('Cooking Essentials','Cooking oil, salt, sugar, spices'),
    ('Personal Care',     'Soap, shampoo, toothpaste, lotion'),
    ('Snacks',            'Biscuits, crisps, sweets, chocolate'),
    ('Household',         'Cleaning products, detergents, tissue'),
    ('Frozen Foods',      'Frozen meat, fish, vegetables'),
    ('Fresh Produce',     'Fruits, vegetables, fresh herbs');

INSERT INTO products (category_id,product_name,supplier,unit_price,cost_price,stock_quantity) VALUES
    (1,'Coca-Cola 500ml','Coca-Cola Beverages Africa',  2500,  1600, 850),
    (1,'Club Soda 300ml','Crown Beverages Uganda',      1500,  900,  620),
    (1,'Mirinda Orange 500ml','Pepsi-Cola Uganda',      2500,  1600, 590),
    (1,'Rwenzori Water 500ml','Rwenzori Beverages',     1200,  700,  1200),
    (1,'Riham Cola 500ml','Riham Foods Uganda',         2000,  1200, 445),
    (2,'Ugali Flour 2kg','Nakatembe Mills',             8500,  5500, 380),
    (2,'Golden Rice 5kg','Tilda Uganda',               22000, 14000, 210),
    (2,'Posho Maize Meal 2kg','Nakatembe Mills',        7000,  4200, 450),
    (2,'Semovita 1.5kg','Dangote Uganda',              12000,  7500, 195),
    (2,'Wheat Flour 2kg','Kampala Flour Mills',         9500,  6000, 320),
    (3,'Lato Full Cream Milk 500ml','Sameer Agriculture',3500,  2100, 280),
    (3,'Brookside Yoghurt 400g','Brookside Dairy',      6500,  4000, 175),
    (3,'Jesa Fresh Milk 1L','Jesa Farm Dairy',          4800,  3000, 240),
    (3,'Eggs (Tray of 30)','Kenchic Uganda',           18000, 11000, 95),
    (4,'Rina Cooking Oil 2L','Bidco Africa',           22000, 14000, 165),
    (4,'Mukwano Cooking Oil 1L','Mukwano Industries',  11500,  7000, 290),
    (4,'Kensalt Salt 1kg','Kensalt Uganda',             3200,  1900, 520),
    (4,'Sugar 2kg','Kakira Sugar Works',                9800,  6200, 385),
    (5,'Protex Soap 175g','Reckitt Benckiser',          4500,  2700, 420),
    (5,'Colgate Toothpaste 100ml','Colgate-Palmolive',  6500,  3900, 310),
    (5,'Vaseline Lotion 200ml','Unilever East Africa', 12000,  7200, 225),
    (5,'Dove Soap 100g','Unilever East Africa',         5500,  3300, 380),
    (6,'Britannia Biscuits 200g','Britania Industries', 4500,  2700, 460),
    (6,'Pringles Original 150g','Kelloggs',            18000, 10800, 120),
    (6,'Orbit Gum','Wrigley Africa',                   3000,  1800, 680),
    (7,'Ariel Detergent 500g','P&G East Africa',       12000,  7200, 295),
    (7,'Harpic Toilet Cleaner','Reckitt Benckiser',    14000,  8400, 180),
    (7,'Softex Tissues 200 sheets','Bidco Africa',      6500,  3900, 350);

INSERT INTO orders
    (customer_id,store_id,employee_id,order_date,status,payment_method,total_amount,discount_amount)
VALUES
    (8, 1,1,'2024-09-01','completed','mobile_money',87500,0),
    (1, 1,2,'2024-09-02','completed','cash',34200,0),
    (3, 2,3,'2024-09-03','completed','card',58700,5000),
    (7, 5,7,'2024-09-04','completed','card',125000,0),
    (2, 1,9,'2024-09-05','completed','mobile_money',28900,0),
    (14,5,7,'2024-09-08','completed','card',46500,0),
    (11,2,3,'2024-09-09','completed','cash',67300,0),
    (5, 5,7,'2024-09-10','completed','card',89000,10000),
    (8, 1,1,'2024-09-11','completed','mobile_money',112000,0),
    (17,4,5,'2024-09-12','completed','cash',43200,0),
    (1, 1,2,'2024-09-15','completed','cash',51800,0),
    (16,2,8,'2024-09-16','completed','mobile_money',38400,0),
    (4, 3,4,'2024-09-17','completed','cash',29700,0),
    (7, 5,7,'2024-09-18','completed','card',98500,0),
    (20,1,9,'2024-09-19','completed','mobile_money',56200,0),
    (12,3,4,'2024-09-22','completed','cash',34900,0),
    (8, 1,1,'2024-09-23','completed','mobile_money',78300,5000),
    (6, 4,5,'2024-09-24','completed','cash',41500,0),
    (3, 2,3,'2024-09-25','completed','card',63400,0),
    (10,1,2,'2024-09-26','completed','cash',27600,0),
    (1, 1,1,'2024-10-01','completed','cash',44900,0),
    (7, 5,7,'2024-10-02','completed','card',135000,15000),
    (14,5,7,'2024-10-03','completed','card',72100,0),
    (8, 2,3,'2024-10-06','completed','mobile_money',91200,0),
    (11,2,8,'2024-10-07','completed','mobile_money',48700,0),
    (5, 5,7,'2024-10-08','completed','card',103500,10000),
    (19,4,6,'2024-10-09','completed','cash',31200,0),
    (17,4,5,'2024-10-10','completed','cash',58900,0),
    (2, 1,9,'2024-10-13','completed','mobile_money',35600,0),
    (13,1,2,'2024-10-14','completed','cash',22400,0),
    (8, 1,1,'2024-10-15','completed','mobile_money',87000,0),
    (16,2,3,'2024-10-20','completed','mobile_money',53200,0),
    (9, 3,4,'2024-10-21','completed','cash',41800,0),
    (7, 5,7,'2024-10-22','completed','card',156000,20000),
    (20,1,9,'2024-10-27','completed','cash',38700,0),
    (1, 1,2,'2024-11-01','completed','cash',62300,0),
    (7, 5,7,'2024-11-03','completed','card',118000,0),
    (8, 1,1,'2024-11-04','completed','mobile_money',94500,5000),
    (14,5,7,'2024-11-05','completed','card',81200,0),
    (11,2,3,'2024-11-06','completed','mobile_money',57400,0),
    (3, 2,8,'2024-11-07','completed','card',73800,0),
    (17,4,5,'2024-11-10','completed','cash',46100,0),
    (5, 5,7,'2024-11-11','completed','card',127500,15000),
    (2, 1,9,'2024-11-12','completed','mobile_money',39200,0),
    (10,1,2,'2024-11-13','completed','cash',28500,0),
    (8, 1,1,'2024-11-14','completed','mobile_money',105000,0),
    (16,2,3,'2024-11-17','completed','mobile_money',64700,0),
    (6, 4,5,'2024-11-18','completed','cash',33900,0),
    (4, 3,4,'2024-11-19','completed','cash',51300,0),
    (20,1,9,'2024-11-20','completed','cash',42600,0),
    (7, 5,7,'2024-11-21','completed','card',143000,20000),
    (12,3,10,'2024-11-24','completed','cash',36800,0),
    (9, 3,4,'2024-11-25','completed','cash',29400,0),
    (1, 1,2,'2024-11-26','completed','cash',71200,0),
    (18,3,10,'2024-11-27','completed','cash',47900,0),
    (19,4,6,'2024-11-28','completed','cash',38100,0),
    (8, 1,1,'2024-11-29','completed','mobile_money',118000,10000),
    (15,2,8,'2024-11-30','completed','card',83500,0),
    (13,1,9,'2024-11-30','completed','cash',24700,0),
    (14,5,7,'2024-11-30','completed','card',95200,0),
    (11,2,3,'2024-11-30','completed','mobile_money',68400,0);

-- Order items (sampling across orders)
INSERT INTO order_items (order_id,product_id,quantity,unit_price,subtotal) VALUES
    (1,15,2,22000,44000),(1,17,1,3200,3200),(1,19,2,4500,9000),(1,8,3,7000,21000),
    (2,4,4,1200,4800),(2,1,3,2500,7500),(2,10,2,9500,19000),(2,13,1,4800,4800),
    (3,21,1,12000,12000),(3,22,2,5500,11000),(3,9,2,12000,24000),(3,7,1,22000,22000),
    (4,7,2,22000,44000),(4,26,1,12000,12000),(4,15,2,22000,44000),(4,21,2,12000,24000),
    (5,1,4,2500,10000),(5,4,6,1200,7200),(5,17,2,3200,6400),(5,23,1,4500,4500),
    (6,20,1,6500,6500),(6,24,1,18000,18000),(6,7,1,22000,22000),
    (7,16,2,11500,23000),(7,18,2,9800,19600),(7,11,4,3500,14000),(7,26,1,12000,12000),
    (8,7,2,22000,44000),(8,15,1,22000,22000),(8,21,1,12000,12000),(8,26,1,12000,12000),
    (9,15,2,22000,44000),(9,7,1,22000,22000),(9,21,2,12000,24000),(9,1,4,2500,10000),
    (10,6,2,8500,17000),(10,10,1,9500,9500),(10,17,3,3200,9600),(10,4,6,1200,7200),
    (11,16,1,11500,11500),(11,18,2,9800,19600),(11,12,1,6500,6500),(11,22,2,5500,11000),
    (12,13,2,4800,9600),(12,6,2,8500,17000),(12,17,1,3200,3200),(12,23,2,4500,9000),
    (13,4,6,1200,7200),(13,1,3,2500,7500),(13,8,1,7000,7000),(13,17,2,3200,6400),
    (14,7,2,22000,44000),(14,15,1,22000,22000),(14,21,1,12000,12000),(14,24,1,18000,18000);

SELECT 'SQLite data inserted!' AS status;
SELECT 'Customers: ' || COUNT(*) AS info FROM customers;
SELECT 'Orders: ' || COUNT(*) AS info FROM orders;
SELECT 'Products: ' || COUNT(*) AS info FROM products;
