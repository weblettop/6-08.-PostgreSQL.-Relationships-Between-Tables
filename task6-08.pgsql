CREATE DATABASE students_db_6_08;

CREATE TABLE students (
id SERIAL PRIMARY KEY,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL,
birthday DATE CHECK(birthday <= current_DATE),
phone_number VARCHAR(20) UNIQUE,
"group" VARCHAR(20),
gender VARCHAR(10) CHECK(gender IN ('female', 'male')),
entered_at INT CHECK(entered_at >= 2000),
departament VARCHAR(100) DEFAULT ''
);

ALTER TABLE students 
RENAME COLUMN departament TO department;

CREATE TABLE courses (
  id SERIAL PRIMARY KEY,
  title VARCHAR(100) NOT NULL,
  description TEXT,
  hours INT CHECK(hours > 0)
);

CREATE TABLE exams(
  id SERIAL PRIMARY KEY,
  students_id INT REFERENCES students(id) ON DELETE CASCADE,
  courses_id INT REFERENCES courses(id) ON DELETE CASCADE,
  mark NUMERIC(3,2) CHEcK(mark BETWEEN 0 AND 5)
);

ALTER TABLE exams
RENAME COLUMN students_id TO cstudent_id; 

ALTER TABLE exams
RENAME COLUMN courses_id TO course_id;



INSERT INTO students (first_name, last_name, birthday, phone_number, "group", gender, entered_at, department) 
VALUES
('Петро', 'Петренко', '2004-01-03', '380980000001', 'IPZ-21', 'male', 2021, 'ФІКТ'),
('Олена', 'Косс', '2004-11-22', '380980000002', 'IPZ-21', 'female', 2021, 'ФІКТ'),
('Ірина', 'Явір', '2005-10-21', '380980000003', 'IPZ-22', 'female', 2022, 'ФІКТ'),
('Олег', 'Блум', '2003-01-02', '380980000004', 'IPZ-23', 'male', 2020, 'ФІКТ'),
('Карина', 'Лер', '2003-01-02', '380980000005', 'IPZ-23', 'female', 2020, 'ФІКТ');

UPDATE students
SET birthday = '2004-01-03'
WHERE first_name IN ('Олена');


INSERT INTO courses (title,hours)
VALUES
('Основи програмування',120),
('Бази даних',100),
('Information Technologies',90);

INSERT INTO exams(student_id, course_id, mark)
VALUES
(1,1,4.5),
(1,2,3.2),
(2,1,3.4),
(3,1,NULL),
(4,3,4.8);

SELECT * FROM courses;
SELECT * FROM exams;

--Відобразити імена та прізвища студентів та назви курсів, що ними вивчаються.
SELECT s.first_name, s.last_name, c.title
FROM students AS s
JOIN exams AS e ON s.id = e.student_id
JOIN courses AS c ON e.course_id=c.id;

--Відобразити бали студента Петра Петренка з дисципліни «Основи програмування».
SELECT e.mark
FROM students s
JOIN exams e ON s.id=e.student_id
JOIN courses c ON e.course_id=c.id
WHERE s.first_name = 'Петро'
  AND s.last_name = 'Петренко'
  AND c.title = 'Основи програмування';

--Відобразити студентів, які мають бали нижче 3.5.
SELECT s.first_name, s.last_name, e.mark
FROM students s
JOIN exams e ON s.id = e.student_id
JOIN courses c ON e.course_id = c.id
WHERE e.mark < 3.5 
  OR e.mark IS NULL
  OR e.student_id IS NULL
ORDER BY s.id, e.mark NULLS LAST;

--Відобразити студентів, які прослухали дисципліну «Основи програмування» та мають за неї оцінку.
SELECT s.first_name, s.last_name
FROM students s
JOIN exams e ON s.id = e.student_id
JOIN courses c ON e.course_id = c.id
WHERE c.title = 'Основи програмування'
  AND e.mark IS NOT NULL;

--Відобразити середній бал та кількість курсів, які відвідав кожен студент.
SELECT s.first_name, s.last_name,
COALESCE(ROUND(AVG(e.mark), 2), 0.00) AS avg_mark,
COUNT(e.course_id) AS courses_count
FROM students s
JOIN exams e ON s.id = e.student_id
GROUP BY s.id
ORDER BY avg_mark DESC;

--Відобразити студентів, які мають середній бал вище 4.0.
SELECT s.first_name, s.last_name, ROUND(AVG(e.mark), 2) AS avg_mark 
FROM students s
JOIN exams e ON s.id = e.student_id
GROUP BY s.id
HAVING AVG(e.mark) > 4.0
ORDER BY avg_mark DESC;

--*Відобразити дисципліни, які ще не прослухав жоден студент.
SELECT c.title
FROM courses c
JOIN exams e ON c.id = e.course_id
WHERE e.id IS NULL;

--Отримати список студентів, у яких день народження збігається із днем народження Петра Петренка.
SELECT first_name, last_name, birthday
FROM students 
WHERE birthday = (
  SELECT birthday
  FROM students
  WHERE first_name = 'Петро' AND last_name = 'Петренко'
);

--Відобразити студентів, які мають середній бал вище, ніж Петро Петренко.

SELECT s.first_name, s.last_name, ROUND(AVG(e.mark), 2) AS avg_mark 
FROM students s
JOIN exams e ON s.id = e.student_id
GROUP BY s.id
HAVING AVG(e.mark) > (
  SELECT AVG(e2.mark)
  FROM students s2
  JOIN exams e2 ON s2.id = e2.student_id
  WHERE s2.first_name = 'Петро'
)
ORDER BY avg_mark DESC;

--Отримати список предметів, у яких кількість годин більше, ніж у "Information Technologies".
--courses (title,hours)
SELECT title, hours
FROM courses 
WHERE hours > (
  SELECT hours FROM courses
  WHERE title ='Information Technologies'
)
ORDER BY hours DESC;

--Отримати список студент | предмет | оцінка,де оцінка має бути більшою за будь-яку оцінку Петра Петренка.

SELECT s.first_name || ' ' || s.last_name AS "Студент", c.title AS "Предмет", e.mark AS "Оцінка" 
FROM students s
JOIN exams e ON s.id=e.student_id
JOIN courses c ON e.course_id=c.id 
WHERE e.mark > ALL (
  SELECT e2.mark
  FROM students s2
  JOIN exams e2 ON s2.id=e2.student_id
  WHERE s2.first_name ='Петро'
    AND s2.last_name = 'Петренко' 
)
ORDER BY e.mark DESC;

--*Отримати перелік студентів, які ще не вивчали жодного предмету (спробуйте це зробити різними способами).

SELECT s.first_name || ' ' || s.last_name AS full_name
FROM students s
LEFT JOIN exams e ON s.id = e.student_id
WHERE e.id IS NULL;

SELECT first_name || ' ' || last_name AS full_name
FROM students
WHERE id NOT IN (
  SELECT student_id FROM exams
);

--Вивести студент | предмет | оцінка, щоб оцінка виводилася у літерному вигляді "відмінно", "добре" або "задовільно".

SELECT s.first_name || ' ' || s.last_name AS "Студент", c.title AS "Предмет", 

CASE
    WHEN e.mark >= 4.5 THEN 'відмінно'
    WHEN e.mark >= 3.5 THEN 'добре'
    WHEN e.mark IS NULL THEN 'немає оцінки'
    ELSE 'задовільно'
    END AS "Оцінка"

FROM students s
JOIN exams e ON s.id=e.student_id
JOIN courses c ON e.course_id=c.id;

