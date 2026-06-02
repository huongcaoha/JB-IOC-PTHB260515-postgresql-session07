-- Tạo bảng book
CREATE TABLE book (
                      book_id SERIAL PRIMARY KEY,
                      title VARCHAR(255),
                      author VARCHAR(100),
                      genre VARCHAR(50),
                      price DECIMAL(10,2),
                      description TEXT,
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Insert 500.000 bản ghi giả lập vào PostgreSQL
INSERT INTO book (title, author, genre, price, description)
SELECT
    'Book Title ' || gs,
    'Author ' || (gs % 1000),
    CASE
        WHEN gs % 5 = 0 THEN 'Science'
        WHEN gs % 5 = 1 THEN 'History'
        WHEN gs % 5 = 2 THEN 'Technology'
        WHEN gs % 5 = 3 THEN 'Novel'
        ELSE 'Education'
        END,
    ROUND((RANDOM() * 100 + 10)::NUMERIC, 2),
    'Description for book ' || gs
FROM generate_series(1, 500000) AS gs;
INSERT INTO book (title, author, genre, price, description)VALUES
('abc', 'Rowling123', 'abc', 13213, 'abc123');

--
EXPLAIN ANALYSE  SELECT * FROM book WHERE author LIKE 'Rowling123' or description like 'Description for book 100000';
DROP INDEX idx_book_author;
CREATE INDEX idx_book_author ON book using gin(description);
CREATE INDEX idx_book_search
    ON book
        USING GIN(
                  to_tsvector('english', title || ' ' || description)
            );
EXPLAIN ANALYSE (SELECT * FROM book WHERE author ILIKE 'Rowling');




CREATE INDEX idx_book_genre ON book(genre);



-- Bài tập khá 2
    create table customers(
        customer_id serial primary key ,
        fullName varchar(100) not null ,
        email varchar(100) not null unique ,
        phone varchar(15) not null unique

    );

    create table orders (
        order_id serial primary key ,
        customer_id int not null references customers(customer_id),
        total_amount decimal(10,2) not null check ( total_amount > 0 ),
        order_date date
    );

-- Insert 100 customers
INSERT INTO customers (fullName, email, phone)
SELECT
    'Customer ' || gs,
    'customer' || gs || '@gmail.com',
    '090' || LPAD(gs::TEXT, 7, '0')
FROM generate_series(1, 100) AS gs;

-- Insert 100 orders
INSERT INTO orders (customer_id, total_amount, order_date)
SELECT
    ((gs - 1) % 100) + 1,
    ROUND((RANDOM() * 5000 + 100)::NUMERIC, 2),
    CURRENT_DATE - ((RANDOM() * 365)::INT)
FROM generate_series(1, 100) AS gs;
-- Tạo một View tên v_order_summary hiển thị:
-- full_name, total_amount, order_date
    create view v_order_summary as
    select c.fullname, o.total_amount , o.order_date from customers c
    join orders o on c.customer_id = o.customer_id ;
-- (ẩn thông tin email và phone)
-- Viết truy vấn để xem tất cả dữ liệu từ View
    select * from v_order_summary ;
-- Tạo 1 view lấy về thông tin của tất cả các đơn hàng với điều kiện total_amount ≥ 1 triệu .
--  Sau đó bạn hãy cập nhật lại thông tin 1 bản ghi trong view đó nhé .
    create view v_get_all_order2 as
    select * from orders where total_amount >= 1000000 with check option ;

select * from v_get_all_order2 where order_id =  3 ;

    update v_get_all_order2 set total_amount = 500000 where order_id = 3 ;

create view v_get_all_order3 as
select * from orders where total_amount >= 1000 with check option ;
select * from v_get_all_order3 where order_id =  3 ;

update v_get_all_order3 set total_amount = 500 where order_id = 1 ;
-- Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng
    create view v_monthly_sales as
select extract(month from order_date) as "tháng",  sum(orders.total_amount) as "doanh thu mỗi tháng" from orders
group by extract(month from order_date)
    order by extract(month from order_date);

drop  view v_monthly_sales ;

select * from v_monthly_sales ;


-- Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL