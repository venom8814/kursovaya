-- =====================================================================
--  Курсовой проект: "Разработка базы данных для учёта студентов
--                    в учебном заведении"
--  СУБД: MySQL 8.0+ (InnoDB, UTF-8 / utf8mb4)
--  Файл: students_db.sql  (структура + данные + объекты)
--  Кодировка: UTF-8
-- =====================================================================

DROP DATABASE IF EXISTS student_accounting;
CREATE DATABASE student_accounting
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE student_accounting;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================================
-- 1. СТРУКТУРА ТАБЛИЦ (нормализация: 3NF)
-- =====================================================================

-- Таблица факультетов
CREATE TABLE faculties (
    faculty_id      INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150) NOT NULL UNIQUE,
    dean            VARCHAR(120) NOT NULL,
    founded_year    YEAR NULL
) ENGINE=InnoDB;

-- Таблица учебных групп
CREATE TABLE groups (
    group_id        INT AUTO_INCREMENT PRIMARY KEY,
    faculty_id      INT NOT NULL,
    name            VARCHAR(30)  NOT NULL UNIQUE,
    course          TINYINT      NOT NULL CHECK (course BETWEEN 1 AND 6),
    enrollment_year YEAR         NOT NULL,
    CONSTRAINT fk_group_faculty
        FOREIGN KEY (faculty_id) REFERENCES faculties(faculty_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Таблица студентов
CREATE TABLE students (
    student_id      INT AUTO_INCREMENT PRIMARY KEY,
    group_id        INT NOT NULL,
    last_name       VARCHAR(60)  NOT NULL,
    first_name      VARCHAR(60)  NOT NULL,
    middle_name     VARCHAR(60)  NULL,
    birth_date      DATE         NOT NULL,
    gender          ENUM('М','Ж') NOT NULL,
    email           VARCHAR(120) UNIQUE,
    phone           VARCHAR(20),
    admission_date  DATE         NOT NULL,
    status          ENUM('учится','академ','отчислен','выпускник')
                    NOT NULL DEFAULT 'учится',
    CONSTRAINT fk_student_group
        FOREIGN KEY (group_id) REFERENCES groups(group_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Таблица дисциплин
CREATE TABLE subjects (
    subject_id      INT AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150) NOT NULL UNIQUE,
    hours           SMALLINT     NOT NULL CHECK (hours > 0),
    control_form    ENUM('экзамен','зачёт','диф.зачёт','курсовая') NOT NULL
) ENGINE=InnoDB;

-- Таблица преподавателей
CREATE TABLE teachers (
    teacher_id      INT AUTO_INCREMENT PRIMARY KEY,
    last_name       VARCHAR(60)  NOT NULL,
    first_name      VARCHAR(60)  NOT NULL,
    middle_name     VARCHAR(60)  NULL,
    degree          VARCHAR(60)  NULL,
    email           VARCHAR(120) UNIQUE
) ENGINE=InnoDB;

-- Таблица успеваемости (оценки) — связующая M:N студент-дисциплина-преподаватель
CREATE TABLE grades (
    grade_id        INT AUTO_INCREMENT PRIMARY KEY,
    student_id      INT NOT NULL,
    subject_id      INT NOT NULL,
    teacher_id      INT NOT NULL,
    grade           TINYINT NOT NULL CHECK (grade BETWEEN 2 AND 5),
    grade_date      DATE NOT NULL,
    CONSTRAINT fk_grade_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_grade_subject
        FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_grade_teacher
        FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Журнал аудита (для триггера)
CREATE TABLE audit_log (
    log_id          INT AUTO_INCREMENT PRIMARY KEY,
    table_name      VARCHAR(40)  NOT NULL,
    action          VARCHAR(20)  NOT NULL,
    record_info     VARCHAR(255) NOT NULL,
    log_time        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================================
-- 2. ИНДЕКСЫ (для оптимизации типовых запросов)
-- =====================================================================
CREATE INDEX idx_student_lastname ON students(last_name);
CREATE INDEX idx_grade_student    ON grades(student_id);
CREATE INDEX idx_grade_subject    ON grades(subject_id);


-- =====================================================================
-- 3. ЗАПОЛНЕНИЕ ДАННЫМИ
-- =====================================================================

INSERT INTO faculties (name, dean, founded_year) VALUES
('Факультет информационных технологий', 'Соколов А.В.', 2005),
('Экономический факультет',             'Петрова М.И.', 1998),
('Факультет менеджмента',               'Кузнецов Д.С.', 2002);

INSERT INTO groups (faculty_id, name, course, enrollment_year) VALUES
(1, 'ИСП-21', 3, 2021),
(1, 'ИСП-22', 2, 2022),
(2, 'ЭК-21',  3, 2021),
(3, 'МН-23',  1, 2023);

INSERT INTO students
    (group_id, last_name, first_name, middle_name, birth_date, gender, email, phone, admission_date, status) VALUES
(1, 'Иванов',   'Иван',    'Иванович',   '2003-04-12', 'М', 'ivanov@vshp.online',   '+79101112233', '2021-09-01', 'учится'),
(1, 'Петров',   'Пётр',    'Сергеевич',  '2003-07-25', 'М', 'petrov@vshp.online',   '+79101112234', '2021-09-01', 'учится'),
(1, 'Смирнова', 'Анна',    'Олеговна',   '2004-01-30', 'Ж', 'smirnova@vshp.online', '+79101112235', '2021-09-01', 'учится'),
(2, 'Кузьмина', 'Мария',   'Андреевна',  '2004-11-05', 'Ж', 'kuzmina@vshp.online',  '+79101112236', '2022-09-01', 'учится'),
(2, 'Фёдоров',  'Алексей', 'Дмитриевич', '2004-03-18', 'М', 'fedorov@vshp.online',  '+79101112237', '2022-09-01', 'академ'),
(3, 'Николаев', 'Дмитрий', 'Павлович',   '2003-09-09', 'М', 'nikolaev@vshp.online', '+79101112238', '2021-09-01', 'учится'),
(3, 'Орлова',   'Елена',   'Викторовна', '2003-12-22', 'Ж', 'orlova@vshp.online',   '+79101112239', '2021-09-01', 'выпускник'),
(4, 'Зайцев',   'Игорь',   'Романович',  '2005-06-14', 'М', 'zaytsev@vshp.online',  '+79101112240', '2023-09-01', 'учится');

INSERT INTO subjects (name, hours, control_form) VALUES
('Базы данных',                  120, 'экзамен'),
('Программирование на Python',   140, 'диф.зачёт'),
('Высшая математика',            160, 'экзамен'),
('Экономическая теория',         100, 'зачёт'),
('Операционные системы',          90, 'зачёт');

INSERT INTO teachers (last_name, first_name, middle_name, degree, email) VALUES
('Ткачев',   'Павел',  'Сергеевич',   'к.ф.н.',  'tkachev@vshp.online'),
('Морозова', 'Ольга',  'Николаевна',  'к.т.н.',  'morozova@vshp.online'),
('Лебедев',  'Сергей', 'Александрович','д.т.н.',  'lebedev@vshp.online');

INSERT INTO grades (student_id, subject_id, teacher_id, grade, grade_date) VALUES
(1, 1, 1, 5, '2024-01-15'),
(1, 2, 2, 4, '2024-01-20'),
(1, 3, 3, 5, '2024-01-25'),
(2, 1, 1, 4, '2024-01-15'),
(2, 2, 2, 3, '2024-01-20'),
(3, 1, 1, 5, '2024-01-15'),
(3, 3, 3, 4, '2024-01-25'),
(4, 2, 2, 5, '2024-01-20'),
(4, 5, 2, 4, '2024-01-22'),
(6, 4, 1, 3, '2024-01-18'),
(7, 4, 1, 5, '2024-01-18'),
(8, 2, 2, 4, '2024-01-20');


-- =====================================================================
-- 4. ПРЕДСТАВЛЕНИЕ (VIEW) — средний балл студентов
-- =====================================================================
CREATE OR REPLACE VIEW v_student_avg AS
SELECT  s.student_id,
        CONCAT(s.last_name,' ',s.first_name,' ',IFNULL(s.middle_name,'')) AS fio,
        g.name           AS group_name,
        f.name           AS faculty,
        ROUND(AVG(gr.grade),2) AS avg_grade,
        COUNT(gr.grade_id)     AS grades_count
FROM students s
JOIN groups   g  ON s.group_id   = g.group_id
JOIN faculties f ON g.faculty_id = f.faculty_id
LEFT JOIN grades gr ON s.student_id = gr.student_id
GROUP BY s.student_id, fio, g.name, f.name;

-- =====================================================================
-- 5. ХРАНИМАЯ ФУНКЦИЯ — возраст студента (полных лет)
-- =====================================================================
DELIMITER //
CREATE FUNCTION fn_student_age(p_student_id INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_birth DATE;
    DECLARE v_age   INT;
    SELECT birth_date INTO v_birth
        FROM students WHERE student_id = p_student_id;
    SET v_age = TIMESTAMPDIFF(YEAR, v_birth, CURDATE());
    RETURN v_age;
END //
DELIMITER ;

-- =====================================================================
-- 6. ХРАНИМАЯ ПРОЦЕДУРА с транзакцией, переменными, условием
--    и обработчиком исключений — выставление оценки
-- =====================================================================
DELIMITER //
CREATE PROCEDURE sp_add_grade(
    IN  p_student_id INT,
    IN  p_subject_id INT,
    IN  p_teacher_id INT,
    IN  p_grade      TINYINT,
    OUT p_result     VARCHAR(100)
)
BEGIN
    -- 3 переменные
    DECLARE v_exists      INT DEFAULT 0;
    DECLARE v_status      VARCHAR(20);
    DECLARE v_today       DATE DEFAULT CURDATE();

    -- ОБРАБОТЧИК ИСКЛЮЧЕНИЙ: откат транзакции при любой SQL-ошибке
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Ошибка: операция отменена (ROLLBACK).';
    END;

    -- НАЧАЛО ТРАНЗАКЦИИ
    START TRANSACTION;

        -- УСЛОВИЕ 1: проверка диапазона оценки
        IF p_grade < 2 OR p_grade > 5 THEN
            SET p_result = 'Ошибка: оценка должна быть от 2 до 5.';
            ROLLBACK;
        ELSE
            -- проверка существования студента
            SELECT COUNT(*), MAX(status) INTO v_exists, v_status
                FROM students WHERE student_id = p_student_id;

            -- УСЛОВИЕ 2: студент существует и не отчислен
            IF v_exists = 0 THEN
                SET p_result = 'Ошибка: студент не найден.';
                ROLLBACK;
            ELSEIF v_status = 'отчислен' THEN
                SET p_result = 'Ошибка: студент отчислен, оценку выставить нельзя.';
                ROLLBACK;
            ELSE
                INSERT INTO grades(student_id, subject_id, teacher_id, grade, grade_date)
                VALUES (p_student_id, p_subject_id, p_teacher_id, p_grade, v_today);
                COMMIT;
                SET p_result = CONCAT('Успех: оценка ', p_grade, ' добавлена.');
            END IF;
        END IF;
END //
DELIMITER ;

-- =====================================================================
-- 7. ТРИГГЕР — аудит при удалении студента
-- =====================================================================
DELIMITER //
CREATE TRIGGER trg_student_after_delete
AFTER DELETE ON students
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(table_name, action, record_info)
    VALUES ('students', 'DELETE',
            CONCAT('Удалён студент ID=', OLD.student_id,
                   ' (', OLD.last_name, ' ', OLD.first_name, ')'));
END //
DELIMITER ;

-- =====================================================================
-- 8. РОЛИ И ПОЛЬЗОВАТЕЛИ (2 роли: администратор и преподаватель)
-- =====================================================================
DROP ROLE IF EXISTS role_admin, role_teacher;
CREATE ROLE role_admin;
CREATE ROLE role_teacher;

-- Администратор: полный доступ
GRANT ALL PRIVILEGES ON student_accounting.* TO role_admin;

-- Преподаватель: чтение данных + право выставлять оценки
GRANT SELECT ON student_accounting.* TO role_teacher;
GRANT INSERT, UPDATE ON student_accounting.grades TO role_teacher;
GRANT EXECUTE ON PROCEDURE student_accounting.sp_add_grade TO role_teacher;

-- Назначение ролей пользователям
CREATE USER IF NOT EXISTS 'admin_user'@'localhost'   IDENTIFIED BY 'Admin#2025';
CREATE USER IF NOT EXISTS 'teacher_user'@'localhost' IDENTIFIED BY 'Teacher#2025';
GRANT role_admin   TO 'admin_user'@'localhost';
GRANT role_teacher TO 'teacher_user'@'localhost';
SET DEFAULT ROLE ALL TO 'admin_user'@'localhost';
SET DEFAULT ROLE ALL TO 'teacher_user'@'localhost';

-- =====================================================================
-- 9. ТИПОВЫЕ ЗАПРОСЫ (5 штук)
-- =====================================================================

-- Запрос 1: список студентов с группой и факультетом
-- SELECT s.last_name, s.first_name, g.name AS grp, f.name AS faculty
-- FROM students s
-- JOIN groups g    ON s.group_id   = g.group_id
-- JOIN faculties f ON g.faculty_id = f.faculty_id
-- ORDER BY f.name, g.name, s.last_name;

-- Запрос 2: средний балл по каждому студенту (через представление)
-- SELECT * FROM v_student_avg ORDER BY avg_grade DESC;

-- Запрос 3: средний балл по дисциплинам
-- SELECT sub.name, ROUND(AVG(gr.grade),2) AS avg_grade, COUNT(*) AS cnt
-- FROM grades gr JOIN subjects sub ON gr.subject_id = sub.subject_id
-- GROUP BY sub.name ORDER BY avg_grade DESC;

-- Запрос 4: количество студентов на каждом факультете
-- SELECT f.name, COUNT(s.student_id) AS students_cnt
-- FROM faculties f
-- LEFT JOIN groups g  ON f.faculty_id = g.faculty_id
-- LEFT JOIN students s ON g.group_id  = s.group_id
-- GROUP BY f.name;

-- Запрос 5: отличники (средний балл = 5)
-- SELECT fio, group_name, avg_grade FROM v_student_avg WHERE avg_grade = 5;

-- =====================================================================
-- 10. ПРИМЕР ВЫЗОВА ПРОЦЕДУРЫ И ФУНКЦИИ
-- =====================================================================
-- CALL sp_add_grade(2, 3, 3, 5, @res); SELECT @res;
-- SELECT fio, fn_student_age(student_id) AS age FROM v_student_avg;

-- Конец файла students_db.sql
