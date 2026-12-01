create database foodapp_db;
use foodapp_db;

create table restaurants(
restaurant_id int primary key auto_increment,
name varchar(30) not null,
city varchar(30),
cuisine_type varchar(50),
rating decimal(3,1));

insert into restaurants(name,city,cuisine_type,rating)values
('Spice Gardan','Rajkot','Gujarati','4.6'),
('The Food Hub','Rajkot','Gujarati','4.1'),
('Pizza Place','Baroda','Panjabi','4.2'),
('Royal','Surat','Indian','3.9'),
('Test of India','Rajkot','Gujarati','4.8'),
('Ocean Restaurants','Rajkot','Seafood','4.1');

update restaurants set rating=4.9 where rating=3.9;
delete from restaurants where name='Ocean Restaurants';

select *from restaurants order by rating desc;

/*------------------------------------------*/

create table orders(
order_id int primary key auto_increment,
restaurant_id int,
foreign key(restaurant_id) references restaurants(restaurant_id),
customer_name varchar(30),
total_amount int,
order_date date);

insert into orders(restaurant_id, customer_name, total_amount, order_date) values
(1, 'rahul', 1200, '2026-11-20'),
(1, 'priya', 1800, '2026-11-22'),
(1, 'amit', 2500, '2026-11-25'),
(2, 'jay', 900, '2026-11-21'),
(2, 'riya', 1500, '2026-11-23'),
(2, 'karan', 2200, '2026-11-26'),
(3, 'neha', 1000, '2026-11-19'),
(3, 'mehul', 2000, '2026-11-24'),
(3, 'krish', 3000, '2026-11-27'),
(4, 'isha', 800, '2026-11-20'),
(4, 'parth', 1700, '2026-11-26'),
(4, 'meet', 2800, '2026-11-28');

select restaurant_id,sum(total_amount)as total_revenue,avg(total_amount)as Average_order from orders group by restaurant_id;

select restaurant_id,sum(total_amount)as total_revenue from orders group by restaurant_id having total_revenue>5000;

select *from orders order by order_date desc limit 5;

/*------------------------------------------*/

create table menu_item(
item_id int primary key auto_increment,
restaurant_id int,
foreign key(restaurant_id) references restaurants(restaurant_id),
item_name varchar(50),
price int,
category varchar(50));

insert into menu_item(restaurant_id, item_name, price, category) values
(1, 'pizza', 250, 'fast food'),
(1, 'burger', 120, 'fast food'),
(1, 'sandwich', 100, 'snacks'),
(2, 'pasta', 200, 'italian'),
(2, 'garlic bread', 150, 'snacks'),
(2, 'cold coffee', 90, 'beverages'),
(3, 'paneer tikka', 220, 'starter'),
(3, 'veg thali', 180, 'main course'),
(3, 'dal rice', 140, 'main course'),
(4, 'dosa', 100, 'south indian'),
(4, 'idli', 60, 'south indian'),
(4, 'vadapav', 40, 'fast food');

select r.name,m.item_name,m.price from restaurants as r inner join menu_item as m
on r.restaurant_id=m.restaurant_id;

select *from menu_item;

select *from restaurants left join menu_item on 
restaurants.restaurant_id=menu_item.restaurant_id;

create view restaurant_menu_summary as select r.name,
count(m.item_id) as total_menu_items,avg(m.price) as average_price
from restaurants as r left join menu_item as m
on r.restaurant_id = m.restaurant_id group by r.restaurant_id, r.name;

/*------------------------------------------*/

create table customers(
customer_id int primary key auto_increment,
customer_name varchar(50),
wallet_balance decimal(10,2)
);
select *from customers;

insert into customers(customer_name, wallet_balance) values
('rahul', 5000),
('priya', 2000),
('amit', 1000);

drop procedure if exists place_order;

delimiter //

create procedure place_order(
in p_customer_id int,
in p_restaurant_id int,
in p_amount decimal(10,2)
)
begin
    declare balance decimal(10,2);
    declare c_name varchar(50);

    start transaction;

    select wallet_balance, customer_name
    into balance, c_name
    from customers
    where customer_id = p_customer_id
    for update;

    if balance is null or balance < p_amount then
        rollback;
        select 'insufficient wallet balance' as message;
    else
        update customers
        set wallet_balance = wallet_balance - p_amount
        where customer_id = p_customer_id;

        insert into orders(restaurant_id, customer_name, total_amount, order_date)
        values(p_restaurant_id, c_name, p_amount, curdate());

        commit;
        select 'order placed successfully' as message;
    end if;
end;
delimiter //

call place_order(1, 1, 1000);
select * from customers;
select * from orders;

call place_order(1, 1, 1000);

/*------------------------------------------*/

alter table restaurants add created_at timestamp default current_timestamp;
rename table menu_item to menu_items;

alter table orders add item_id int, add quantity int;
alter table orders add foreign key (item_id) references menu_items(item_id);

create view restaurant_sales_summary as
select r.name,
count(o.order_id) as total_orders,
sum(o.total_amount) as total_revenue
from restaurants as r
left join orders as o
on r.restaurant_id = o.restaurant_id
group by r.restaurant_id, r.name;

create table order_audit(
order_id int,
restaurant_id int,
action varchar(20),
log_time datetime
);

delimiter //

create trigger after_order_insert
after insert on orders
for each row
begin
    insert into order_audit(order_id, restaurant_id, action, log_time)
    values(new.order_id, new.restaurant_id, 'INSERT', now());
end;
delimiter //

drop procedure if exists add_order;

delimiter //

create procedure add_order(
in p_customer_name varchar(30),
in p_restaurant_id int,
in p_item_id int,
in p_quantity int
)
begin
    declare v_price int;
    declare v_count int default 0;

    start transaction;

    select count(*) into v_count
    from restaurants
    where restaurant_id = p_restaurant_id;

    if v_count = 0 then
        rollback;
        select 'restaurant not found' as message;
    else
        select price into v_price
        from menu_items
        where item_id = p_item_id
        and restaurant_id = p_restaurant_id;

        if v_price is null or p_quantity <= 0 then
            rollback;
            select 'invalid item or quantity' as message;
        else
            insert into orders(customer_name, restaurant_id, item_id, quantity, total_amount, order_date)
            values(p_customer_name, p_restaurant_id, p_item_id, p_quantity, v_price * p_quantity, curdate());

            commit;
            select 'order added successfully' as message;
        end if;
    end if;
end;
delimiter //

select count(*) as total_orders from orders;
select * from restaurant_sales_summary;
select * from orders;
select * from order_audit;

/*------------------------------------------*/


drop procedure if exists monthly_restaurant_summary;

delimiter //

create procedure monthly_restaurant_summary(
    in p_restaurant_id int,
    in p_month int
)
begin
    select
        count(order_id) as total_orders,
        sum(total_amount) as total_revenue,
        avg(total_amount) as average_order_value
    from orders
    where restaurant_id = p_restaurant_id
    and month(order_date) = p_month
    group by restaurant_id;
end;
delimiter //

call monthly_restaurant_summary(1, 11);
call monthly_restaurant_summary(2, 11);
call monthly_restaurant_summary(1, 10);

drop procedure if exists monthly_restaurant_summary;

delimiter //

create procedure monthly_restaurant_summary(
    in p_restaurant_id int,
    in p_month int
)
begin
    if p_month < 1 or p_month > 12 then
        select 'Invalid month. Enter month between 1 and 12.' as message;
    else
        if (
            select count(*)
            from orders
            where restaurant_id = p_restaurant_id
            and month(order_date) = p_month
        ) = 0 then

            select 'No orders found for this restaurant in this month.' as message;

        else
            select
                restaurant_id,
                count(order_id) as total_orders,
                sum(total_amount) as total_revenue,
                round(avg(total_amount), 2) as average_order_value
            from orders
            where restaurant_id = p_restaurant_id
            and month(order_date) = p_month
            group by restaurant_id;

        end if;
    end if;
end;

delimiter //
