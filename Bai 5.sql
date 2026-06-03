create schema bai_5;

create table bai_5.customers (
    customer_id serial primary key ,
    full_name varchar(100),
    email varchar(100) unique ,
    city varchar(50)
);

create table bai_5.products (
    product_id serial primary key ,
    product_name varchar(100),
    category text[],
    price numeric(10,2)
);

create table bai_5.orders (
    order_id serial primary key ,
    customer_id int,
    foreign key (customer_id) references bai_5.customers(customer_id),
    product_id int,
    foreign key (product_id) references bai_5.products(product_id),
    order_date date,
    quantity int
);

-- Thêm dữ liệu mẫu --
INSERT INTO bai_5.customers(full_name,email,city)
VALUES
    ('Nguyen Van A','a@gmail.com','Ha Noi'),
    ('Tran Thi B','b@gmail.com','Da Nang'),
    ('Le Van C','c@gmail.com','Ho Chi Minh'),
    ('Pham Thi D','d@gmail.com','Hai Phong'),
    ('Hoang Van E','e@gmail.com','Can Tho');

INSERT INTO bai_5.products(
    product_name,
    category,
    price
)
VALUES
    ('Laptop Dell',
     ARRAY['Electronics','Laptop'],
     1500),

    ('iPhone 15',
     ARRAY['Electronics','Phone'],
     1200),

    ('Mechanical Keyboard',
     ARRAY['Electronics','Accessories'],
     800),

    ('Office Chair',
     ARRAY['Furniture'],
     600),

    ('Gaming Mouse',
     ARRAY['Electronics','Accessories'],
     500);

INSERT INTO bai_5.orders(
    customer_id,
    product_id,
    order_date,
    quantity
)
VALUES
    (1,1,'2026-01-01',1),
    (1,3,'2026-01-02',2),

    (2,2,'2026-01-05',1),
    (2,5,'2026-01-10',3),

    (3,1,'2026-01-15',1),
    (3,4,'2026-01-20',2),

    (4,5,'2026-02-01',5),
    (4,3,'2026-02-03',1),

    (5,2,'2026-02-10',1),
    (5,4,'2026-02-12',1);


-- Tìm khách hàng theo email --
EXPLAIN ANALYZE
SELECT *
FROM bai_5.customers
WHERE email = 'a@gmail.com';
-- Thời gian chạy 0.045 --

-- Tìm sản phẩm theo category --
EXPLAIN ANALYZE
SELECT *
FROM bai_5.products
WHERE category @> ARRAY['Electronics'];
-- Thời gian chạy 0.035 --

-- Tìm sản phẩm theo khoảng giá --
EXPLAIN ANALYZE
SELECT *
FROM bai_5.products
WHERE price BETWEEN 500 AND 1000;
-- THời gian chạy 0.027 --

-- Tạo index --
CREATE INDEX idx_customer_email
ON bai_5.customers(email);

-- Hash cho city --
CREATE INDEX idx_customer_city_hash
ON bai_5.customers
    USING HASH(city);

-- GIN cho category --
CREATE INDEX idx_product_category_gin
ON bai_5.products
USING GIN(category);

-- GiST cho price --
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE INDEX idx_product_price_gist
ON bai_5.products
USING GIST(price);

-- Sau khi tạo index --
-- Email --
EXPLAIN ANALYZE
SELECT *
FROM bai_5.customers
WHERE email = 'a@gmail.com';
-- Thời gian chạy 0.025 --

-- Category --
EXPLAIN ANALYZE
SELECT *
FROM bai_5.products
WHERE category @> ARRAY['Electronics'];
-- Thời gian chạy 0.021 --

-- Khoảng giá --
EXPLAIN ANALYZE
SELECT *
FROM bai_5.products
WHERE price BETWEEN 500 AND 1000;
-- Thời gian chạy 0.017

-- Clustered Index theo order_date --
CREATE INDEX idx_orders_order_date
ON bai_5.orders(order_date);

SELECT *
FROM bai_5.orders
ORDER BY order_date;

-- View Top 3 khách hàng mua nhiều nhất --
CREATE VIEW bai_5.v_top_customers AS
SELECT
    c.customer_id,
    c.full_name,
    SUM(o.quantity) AS total_quantity
FROM bai_5.customers c
         JOIN bai_5.orders o
              ON c.customer_id = o.customer_id
GROUP BY c.customer_id,c.full_name
ORDER BY total_quantity DESC;

SELECT *
FROM bai_5.v_top_customers
LIMIT 3;

-- View tổng doanh thu theo sản phẩm --
CREATE VIEW bai_5.v_product_revenue AS
SELECT
    p.product_id,
    p.product_name,
    SUM(o.quantity * p.price) AS revenue
FROM bai_5.products p
         JOIN bai_5.orders o
              ON p.product_id = o.product_id
GROUP BY
    p.product_id,
    p.product_name;

SELECT *
FROM bai_5.v_product_revenue;

-- View cho phép sửa city --
CREATE VIEW bai_5.v_customer_city AS
SELECT
    customer_id,
    full_name,
    city
FROM bai_5.customers;

-- Update qua View --
UPDATE bai_5.v_customer_city
SET city = 'Bac Ninh'
WHERE customer_id = 1;

SELECT *
FROM bai_5.customers
WHERE customer_id = 1;
