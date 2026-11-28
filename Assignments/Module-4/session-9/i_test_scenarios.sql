use canteen_db;

-- Test 1: Valid order
-- ChatGPT expected: Order should be inserted and stock should decrease by 2.
-- MySQL actual: Write the actual result after running in Workbench.

call place_order(1, 2);

select * from orders;
select item_id, stock from menu_items where item_id=1;


-- Test 2: Unknown item
-- ChatGPT expected: Order failed because item 99 does not exist. No stock should change.
-- MySQL actual: Write the actual result after running in Workbench.

call place_order(99, 2);

select * from orders;


-- Test 3: Rollback using savepoint
-- ChatGPT expected: Only the first two order lines should remain from this transaction. The 500 quantity line should be removed.
-- MySQL actual: Write the actual result after running in Workbench.

start transaction;

insert into orders (item_id, quantity, order_date) values (2, 2, curdate());

insert into orders (item_id, quantity, order_date) values (3, 3, curdate());

savepoint test_savepoint;

insert into orders (item_id, quantity, order_date) values (4, 500, curdate());

rollback to test_savepoint;

commit;

select * from orders;