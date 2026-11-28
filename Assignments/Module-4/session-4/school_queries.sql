use school_db;  

select name,class from student where class = '10A' order by name asc;  
select subject_id,marks_obtianed from marks where marks_obtianed>=80 order by marks_obtianed desc; 
select subject_id,marks_obtianed from marks order by marks_obtianed desc limit 3;
select name as student_name from student;

select sum(marks_obtianed) as total_marks from marks where roll_no=1;
select round(avg(marks_obtianed), 2) as average from marks where subject_id=1;
select count(class) as total_student from student where class='10A';

select subject_id, avg(marks_obtianed) as avg_marks from marks group by subject_id;
select roll_no,sum(marks_obtianed) as total_marks from marks group by roll_no order by total_marks desc;
select subject_id,count(marks_obtianed) as total_marks from marks group by subject_id;
select roll_no,sum(marks_obtianed) as total_marks from marks group by roll_no order by total_marks desc limit 1;