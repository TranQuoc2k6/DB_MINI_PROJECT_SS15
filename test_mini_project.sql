create database test_mini_project;
use test_mini_project;

create table students (
	student_id varchar(5) primary key,
    full_name varchar(50) not null,
	total_debt decimal(10,2) default 0
);

create table subjects (
	subject_id varchar(5) primary key,
    subject_name varchar(50) not null,
    credits int check (credits > 0) 
);

create table grades (
	primary key (student_id, subject_id),
    student_id varchar(5),
    foreign key (student_id) references students(student_id),
    subject_id varchar(5),
    foreign key (subject_id) references subjects(subject_id),
    score decimal(4,2) check (score between 0 and 10)
);

create table grade_log (
	log_id int primary key auto_increment,
    student_id varchar(5),
    foreign key (student_id) references students(student_id),
    old_score decimal(4,2),
    new_score decimal(4,2),
    change_date datetime default(current_timestamp())
);

insert into students
values
	('CN153', 'Tran Anh Quoc', 10000000),
	('CN154', 'Duong Thi Bich', 0),
	('CN155', 'Tran Quoc Anh', 60000),
	('CN156', 'Tran Bich Anh', 200000);
    
insert into subjects 
values
	('SUB01', 'Cơ sở dữ liệu', '3'),
	('SUB02', 'Lập trình Python', '4'),
	('SUB03', 'Nhập môn công nghệ thông tin', '2'),
	('SUB04', 'Nhập môn Al', '1'),
	('SUB05', 'Lập trình Scratch', '2');
    
insert into grades
values
	('CN153', 'SUB01', 8.50),
	('CN153', 'SUB02', 7.25),
	('CN154', 'SUB01', 9.00),
	('CN154', 'SUB03', 6.50),
	('CN155', 'SUB02', 10.00),
	('CN156', 'SUB03', 5.75);
    
insert into grade_log (student_id, old_score, new_score, change_date)
values 
	('CN153', 7, 4, '2026-04-01 08:00:00'),
	('CN154', 3, 10, '2026-02-15 07:30:45');
    
-- PHẦN A – CƠ BẢN

-- Câu 1 :
delimiter //
create trigger tg_check_score 
	before insert on grades
    for each row
begin
	if new.score < 0 then 
		set new.score = 0;
	elseif new.score > 10 then
		set new.score = 10;
	else
		insert into grades
        values
			(new.student_id, new.subject_id, score);
	end if;
end;
// delimiter ;

insert into grades
values
	('CN153', 'SUB03', 13);
    
-- Câu 2:
drop procedure if exists sp_add_students;
delimiter //
create procedure sp_add_students (
	in p_student_id varchar(5),
    in p_full_name varchar(50)
)
begin
	start transaction;
    insert into students (student_id, full_name)
    values	
		(p_student_id, p_full_name);
        
	update students
    set total_debt = 5000000
    where student_id = p_student_id;
    commit;
end;
// delimiter ;

call sp_add_students ('SV02', 'Ha Bich Ngoc');

-- Câu 3: 
delimiter //
create trigger tg_log_grade_update 
	after update on grades
    for each row
begin
	insert grade_log (student_id, old_score, new_score, change_date)
    values
		(new.student_id, old.score, new.score, now());
end;
// delimiter ;

update grades
set score = 9
where student_id = 'CN154' and subject_id = 'SUB03';
