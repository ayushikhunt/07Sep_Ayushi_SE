use school_db;

insert into student(roll_no,name,class,city,email)values
(1,'Ayushi','9A','Rajkot','ayushi45@gmail.com'),
(2,'Divanshi','9B','Gondal','divu90@gamil.com'),
(3,'Pooja','9A','Surat','pooja90@gamil.com'),
(4,'Khushi','9A','Mumbai','khushi90@gamil.com'),
(5,'Krisha','9B','Gondal','krisha0@gamil.com'),
(6,'Srushti','9A','Rajkot','srushti90@gamil.com'),
(7,'Aashta','9B','Gondal','as90@gamil.com'),
(8,'Purvisha','9A','Vapi','purvi90@gamil.com');

insert into subjects(subject_name,max_marks)values
('English',80),
('Hindi',89),
('Social Science',91),
('Science',90),
('Maths',99);

select *from student;
select *from subjects;
select *from marks;


insert into marks (roll_no, subject_id, marks_obtianed) values
(1, 1, 85),(1, 2, 76),(1, 3, 90),(1, 4, 65),
(2, 1, 78),(2, 2, 88),(2, 3, 67),(2, 4, 92),
(3, 1, 95),(3, 2, 82),(3, 3, 74),(3, 4, 86),
(4, 1, 56),(4, 2, 69),(4, 3, 80),(4, 4, 91),
(5, 1, 72),(5, 2, 98),(5, 3, 45),(5, 4, 87);

update student set class='10A' where class='9A';

update student set city='Baroda' where city='Vapi';
select *from student;

update marks set marks_obtianed= marks_obtianed+5 where marks_id=2;
select *from marks;

insert into marks (roll_no, subject_id, marks_obtianed)values(1, 1, 85);
delete from marks where roll_no = 1 and subject_id = 1 limit 1;

update marks set marks_obtianed = NULL where roll_no = 2;

delete from marks where roll_no=2;


