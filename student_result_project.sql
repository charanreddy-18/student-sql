
-- Student Result Management System
-- SQLite-compatible SQL script (works in sqlite3)
-- Save this file as student_result_project.sql and run:
--    sqlite3 students.db < student_result_project.sql

PRAGMA foreign_keys = ON;

-- Drop tables if they exist (safe to re-run)
DROP TABLE IF EXISTS marks;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS students;

-- Create tables
CREATE TABLE students (
    student_id   INTEGER PRIMARY KEY,
    name         TEXT NOT NULL,
    class        TEXT
);

CREATE TABLE subjects (
    subject_id   INTEGER PRIMARY KEY,
    subject_name TEXT NOT NULL
);

CREATE TABLE marks (
    mark_id      INTEGER PRIMARY KEY,
    student_id   INTEGER NOT NULL,
    subject_id   INTEGER NOT NULL,
    marks        INTEGER NOT NULL CHECK(marks >= 0 AND marks <= 100),
    FOREIGN KEY(student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY(subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
);

-- Insert sample students
INSERT INTO students (student_id, name, class) VALUES
    (1, 'Anita Singh', '10A'),
    (2, 'Rahul Kumar', '10A'),
    (3, 'Sana Sharma', '10B'),
    (4, 'Vikram Patel', '10B'),
    (5, 'Meera Joshi', '10A'),
    (6, 'Arjun Rao', '10C');

-- Insert sample subjects
INSERT INTO subjects (subject_id, subject_name) VALUES
    (1, 'Mathematics'),
    (2, 'Science'),
    (3, 'English'),
    (4, 'History'),
    (5, 'Computer');

-- Insert sample marks
INSERT INTO marks (student_id, subject_id, marks) VALUES
    (1,1,89), (1,2,76), (1,3,92), (1,4,81), (1,5,95),  -- Anita
    (2,1,67), (2,2,58), (2,3,73), (2,4,69), (2,5,45),  -- Rahul
    (3,1,78), (3,2,88), (3,3,82), (3,4,74), (3,5,80),  -- Sana
    (4,1,91), (4,2,94), (4,3,89), (4,4,90), (4,5,96),  -- Vikram
    (5,1,56), (5,2,61), (5,3,59), (5,4,48), (5,5,70),  -- Meera
    (6,1,72), (6,2,68), (6,3,75), (6,4,70), (6,5,60);  -- Arjun

-- Useful queries (examples you can run in sqlite3)

-- 1) Show full marksheet (student name, subject, marks)
-- Example: list each mark row with student and subject names.
SELECT s.student_id, s.name, s.class, sub.subject_name, m.marks
FROM marks m
JOIN students s ON m.student_id = s.student_id
JOIN subjects sub ON m.subject_id = sub.subject_id
ORDER BY s.student_id, sub.subject_id;

-- 2) Average marks for each student
SELECT s.student_id, s.name,
       ROUND(AVG(m.marks),2) AS avg_marks,
       SUM(m.marks) AS total_marks
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id
ORDER BY avg_marks DESC;

-- 3) Students who scored above 80 in Mathematics (subject_id = 1)
SELECT s.student_id, s.name, m.marks
FROM marks m
JOIN students s ON m.student_id = s.student_id
WHERE m.subject_id = 1 AND m.marks > 80;

-- 4) Top scorer overall (highest average)
-- Uses the AVG computed per student and picks the top 1
SELECT student_id, name, avg_marks FROM (
    SELECT s.student_id, s.name, ROUND(AVG(m.marks),2) AS avg_marks
    FROM students s JOIN marks m ON s.student_id = m.student_id
    GROUP BY s.student_id
) ORDER BY avg_marks DESC LIMIT 1;

-- 5) Top 3 students by total marks
SELECT s.student_id, s.name, SUM(m.marks) AS total_marks
FROM students s JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id
ORDER BY total_marks DESC LIMIT 3;

-- 6) Subject-wise average marks (useful to find difficult subjects)
SELECT sub.subject_id, sub.subject_name, ROUND(AVG(m.marks),2) AS avg_marks
FROM subjects sub
LEFT JOIN marks m ON sub.subject_id = m.subject_id
GROUP BY sub.subject_id;

-- 7) Students failing in any subject (marks < 35)
SELECT DISTINCT s.student_id, s.name
FROM students s
JOIN marks m ON s.student_id = m.student_id
WHERE m.marks < 35;

-- 8) Students who have passed all subjects (assume pass mark 35)
-- Count how many subjects each student has marks for and how many passed.
SELECT s.student_id, s.name
FROM students s
JOIN (
  SELECT student_id,
         SUM(CASE WHEN marks >= 35 THEN 1 ELSE 0 END) AS pass_count,
         COUNT(*) AS total_subjects
  FROM marks
  GROUP BY student_id
) t ON s.student_id = t.student_id
WHERE t.pass_count = t.total_subjects;

-- 9) Add a new student (example)
-- INSERT INTO students (name, class) VALUES ('New Student', '10C');

-- 10) Update marks (example)
-- UPDATE marks SET marks = 85 WHERE student_id = 2 AND subject_id = 5;

-- 11) Delete a student and all their marks (foreign key cascade)
-- DELETE FROM students WHERE student_id = 6;

-- 12) Create a view for easy marksheet access (optional)
CREATE VIEW IF NOT EXISTS view_student_avg AS
SELECT s.student_id, s.name, s.class, ROUND(AVG(m.marks),2) AS avg_marks, SUM(m.marks) AS total_marks
FROM students s JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id;

-- Final message (select to verify view)
SELECT * FROM view_student_avg ORDER BY avg_marks DESC;
