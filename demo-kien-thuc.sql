create schema shop_manager ;
    create table shops(
    id serial primary key ,
    name varchar(100) not null unique ,
    address varchar(150) not null ,
    location point not null
    );
create index idx_shop_location on shop_manager.shops using gist(location);
explain analyse select * from shop_manager.shops
order by location <-> point(21.028511, 105.804817)
limit 5;
cluster shop_manager.shops using idx_shop_location ;

drop index shop_manager.idx_shop_location;



INSERT INTO shop_manager.shops (name, address, location)
SELECT
    'Shop ' || i || ' - ' || substr(md5(random()::text), 1, 6),
    floor(random() * 1000 + 1)::int || ' Đường số ' || floor(random() * 100 + 1)::int || ', Quận ' || floor(random() * 12 + 1)::int,
    point(random() * 180 - 90, random() * 360 - 180)
FROM generate_series(1, 20000) AS s(i);

create index idx_shops_address on shop_manager.shops (address);
explain analyse select * from shop_manager.shops where address like '376 Đường số 86, Quận 12';
drop index  shop_manager.idx_shops_address ;
drop table shop_manager.shops;

truncate table shop_manager.shops ;

create table shop_manager.customers(
  id serial primary key  ,
  fullName varchar(50) not null ,
  age int not null check ( age > 0  ),
  interest varchar(50)[] not null
);

DO $$
    DECLARE
        -- Định nghĩa tập hợp các sở thích đa dạng để hệ thống chọn ngẫu nhiên
        interest_pool text[] := ARRAY['Shopping', 'Technology', 'Sports', 'Cooking', 'Travel', 'Books', 'Music', 'Movies', 'Fashion', 'Gaming'];
    BEGIN
        INSERT INTO shop_manager.customers (fullName, age, interest)
        SELECT
            -- 1. Sinh fullName ngẫu nhiên theo số thứ tự để tránh trùng lặp hoàn toàn
            'Customer ' || i || ' - ' || substr(md5(random()::text), 1, 4),

            -- 2. Sinh số tuổi hợp lệ từ 18 đến 65 (thỏa mãn điều kiện CHECK age > 0)
            floor(random() * (65 - 18 + 1) + 18)::int,

            -- 3. Sinh một mảng chứa từ 1 đến 3 sở thích ngẫu nhiên không trùng nhau
            ARRAY(
                    SELECT interest_pool[floor(random() * 10 + 1)::int]
                    FROM generate_series(1, floor(random() * 3 + 1)::int)
                    GROUP BY 1 -- Group by để loại bỏ phần tử trùng nếu hàm random() chọn trúng cùng một vị trí
            )::varchar(50)[]

        FROM generate_series(1, 20000) AS s(i);
    END $$;


create view base_info_customer as
    select id  ,fullname ,age from shop_manager.customers ;


select * from shop_manager.customers;


create view base_info_customer2 as
select * from shop_manager.customers ;

insert into base_info_customer2 (id,fullname,age ,interest)
values (60000,'Nguyễn Văn A',32,'{Sports}');

create view  base_info_customer3 as
select id  ,fullname ,age * 2 as newAge , interest from shop_manager.customers ;
drop view base_info_customer3 ;

insert into base_info_customer3 (id,fullname,newAge ,interest)
values (60000,'Nguyễn Văn A',32,'{Sports}');

create view  base_info_customer4 as
select id  ,fullname ,age  from shop_manager.customers
where age > 30 with check option ;

update base_info_customer4
set age = 35 where id = 1 ;

create materialized view view_customer_01062026 as
select * from shop_manager.customers;

select * from view_customer_01062026 ;

update shop_manager.customers
set age = 50 where id = 2 ;
select * from shop_manager.customers where id = 2;

refresh materialized view view_customer_01062026 ;

