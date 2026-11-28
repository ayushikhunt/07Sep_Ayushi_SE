create database canteen_db;
use canteen_db;

create table menu_items(
item_id int primary key,
item_name varchar(30),
price int,
stock int);

create table orders(
order_id int primary key auto_increment,
item_id int,
quantity int,
order_date date,
foreign key (item_id)references menu_items(item_id)
);

insert into menu_items (item_id, item_name, price, stock) values
(1, 'Samosa', 15, 50),
(2, 'Dabeli', 20, 40),
(3, 'Sandwich', 40, 30),
(4, 'Vadapav', 20, 60),
(5, 'Tea', 10, 100),
(6, 'Pizza', 80, 20);

select *from menu_items;

delimiter //
create  procedure show_item_status(in p_item_id int)
begin
	declare v_stock int;
	select stock into v_stock from menu_items where item_id=p_item_id;
    if v_stock=0 then
        select 'Out of stock';
	elseif v_stock<20 then
        select 'Low stock';
    else
        select 'In stock';
    end if;
end;
delimiter //

update menu_items set stock=0 where item_id=1;
update menu_items set stock=10 where item_id=2;
update menu_items set stock=50 where item_id=3;

call show_item_status(1);
call show_item_status(2);
call show_item_status(3);

delimiter //
create procedure restock_all(in p_amount int)
begin
    declare v_counter int default 1;
    my_loop: loop
        if v_counter > 6 then
            leave my_loop;
        end if;
        update menu_items set stock = stock + p_amount where item_id = v_counter;
        set v_counter = v_counter + 1;
    end loop my_loop;
end ;
delimiter//

call restock_all(25);

select * from menu_items;

delimiter //
create procedure inventory_value(out p_total decimal(10,2))
begin
    declare v_done int default 0;
    declare v_price int;
    declare v_stock int;
    declare item_cursor cursor for
    select price, stock from menu_items;
    declare continue handler for not found
    set v_done = 1;
    set p_total = 0;
    open item_cursor;
    read_loop: loop
        fetch item_cursor into v_price, v_stock;
        if v_done = 1 then
            leave read_loop;
        end if;
        set p_total = p_total + (v_price * v_stock);
    end loop;
    close item_cursor;
end ;
delimiter //

call inventory_value(@total);

select @total;

select sum(price * stock) as total_inventory_value from menu_items;

delimiter //

create procedure place_order(in p_item_id int, in p_qty int)
begin
    declare exit handler for sqlexception
    begin
        rollback;
        select 'Order failed';
    end;

    start transaction;

    insert into orders (item_id, quantity, order_date)
    values (p_item_id, p_qty, curdate());

    update menu_items
    set stock = stock - p_qty
    where item_id = p_item_id;

    commit;
end;
delimiter //

call place_order(1, 2);
call place_order(99, 2);
select * from menu_items;
select * from orders;

start transaction;

insert into orders (item_id, quantity, order_date) values (1, 2, curdate());
insert into orders (item_id, quantity, order_date) values (2, 3, curdate());

savepoint my_savepoint;
insert into orders (item_id, quantity, order_date) values (3, 500, curdate());

rollback to my_savepoint;
commit;
select * from orders;

use canteen_db;

drop trigger if exists trg_reduce_stock;

delimiter //

create trigger trg_reduce_stock
after insert on orders
for each row
begin
    update menu_items
    set stock = stock - new.quantity
    where item_id = new.item_id;
end;
delimiter //

drop procedure if exists place_order;

delimiter //
create procedure place_order(in p_item_id int, in p_qty int)
begin
    declare exit handler for sqlexception
    begin
        rollback;
        select 'Order failed';
    end;

    start transaction;

    insert into orders (item_id, quantity, order_date)
    values (p_item_id, p_qty, curdate());

    commit;
end;
delimiter //

select stock from menu_items where item_id=1;
call place_order(1, 3);
select stock from menu_items where item_id=1;