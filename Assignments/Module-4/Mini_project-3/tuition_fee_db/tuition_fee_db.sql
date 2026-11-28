create database tuition_fee_db;
use tuition_fee_db;

create table students(
student_id int primary key,
name varchar(20),
class text,
city varchar(30));

create table courses(
course_id int primary key,
course_name varchar(20),
monthly_fee int);

create table payments(
payment_id int primary key,
amount int,
paid_on date,
student_id int,
foreign key(student_id)references students(student_id),
course_id int,
foreign key(course_id)references courses(course_id)); 

insert into students(student_id,name,class,city)values
(1,'Ayushi','12A','Rajkot'),
(2,'Divanshi','12B','Gondal'),
(3,'Pooja','12A','Mumbai'),
(4,'Geeta','12B','Baroda'),
(5,'Sita','12A','Vapi');

select *from students;

insert into courses(course_id,course_name,monthly_fee)values
(1,'BCA',2400),
(2,'BBA',1800),
(3,'BCOM',1000);

select *from courses;

insert into payments (payment_id,student_id, course_id, amount, paid_on) values
(1,1, 1, 2400, '2026-10-05'),
(2,2, 2, 1800, '2026-10-08'),
(3,3, 3, 1000, '2026-10-12'),
(4,4, 1, 2400, '2026-10-15'),
(5,5, 2, 1800, '2026-10-20'),
(6,1, 2, 1800, '2026-11-05'),
(7,2, 3, 1000, '2026-11-08'),
(8,3, 1, 2400, '2026-11-12'),
(9,4, 2, 1800, '2026-11-15'),
(10,5, 3, 1000, '2026-11-20');

select * from payments;

update courses set monthly_fee=2500 where monthly_fee=2400;
delete from payments where payment_id=9; 

select s.name,p.amount,paid_on,c.course_name,p.course_id  from students as s inner join payments as p on 
s.student_id=p.student_id inner join courses as c on c.course_id=p.course_id order by paid_on;

delimiter $$

create procedure monthly_fee_summary(in p_month int, in p_year int)
begin

    select c.course_name, count(p.payment_id) as total_payments, sum(p.amount) as total_collected
    from courses as c inner join payments as p on c.course_id = p.course_id where month(p.paid_on) = p_month 
    and year(p.paid_on) = p_year group by c.course_id, c.course_name;

    select sum(amount) as grand_total
    from payments
    where month(paid_on) = p_month and year(paid_on) = p_year;
end $$

delimiter ;

call monthly_fee_summary(10, 2026);
call monthly_fee_summary(11, 2026);
