use school_db;

alter table marks add constraint fk_marks_student foreign key(roll_no) references student(roll_no);  
alter table marks add constraint fk_makrs_subjects foreign key(subject_id) references subjects(subject_id);

insert into marks (roll_no) values(99);

/*15:53:19	insert into marks (roll_no) values(99)	Error Code: 1452. 
Cannot add or update a child row: a foreign key constraint fails (`school_db`.`marks`, CONSTRAINT `fk_marks_student` FOREIGN KEY (`roll_no`) 
REFERENCES `student` (`roll_no`))*/

SELECT s.name, sub.subject_name, m.marks_obtianed, sub.max_marks FROM student AS s INNER JOIN marks AS m ON 
s.roll_no = m.roll_no INNER JOIN subjects AS sub ON m.subject_id = sub.subject_id WHERE s.roll_no = 1 
ORDER BY sub.subject_name;

insert into student (roll_no,name, class, city)values (9,'Jay', '10A', 'Rajkot');
select s.roll_no, s.name from student as s left join marks as m on s.roll_no = m.roll_no where m.marks_id is null;

select sub.subject_id, sub.subject_name, count(m.marks_id) as total_marks
from marks as m right join subjects as sub on m.subject_id = sub.subject_id
group by sub.subject_id, sub.subject_name;
