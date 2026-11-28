create database school_db;
use school_db;

create table student(
roll_no integer primary key,
name varchar(50) not null,
class varchar(10),
city varchar(30)); 

select *from student;

create table subjects(
subject_id int primary key,
subject_name varchar(40) not null,
max_marks int
);

alter table subjects modify column subject_id int auto_increment;

create table marks(
marks_id int primary key auto_increment,
roll_no int,
subject_id int,
marks_obtianed int
);

alter table student add column email varchar(60);
alter table student modify column city varchar(50);
describe student;

create table temp_notes(
temp_id int primary key auto_increment,
notes text
);

drop table temp_notes;

show tables;

