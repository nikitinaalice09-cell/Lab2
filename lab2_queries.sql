-- Лабораторная работа №2, вариант 18

-- Подготовка данных
ALTER TABLE laboratories ADD COLUMN floor INT;

INSERT INTO laboratories
(lab_number, lab_name, activity_type, lab_head, workplaces_count, has_projector, department_number, floor)
VALUES
(104, 'Лаборатория 104', 'Программирование', 'Крылов А.А.', 24, true, 1, 1),
(106, 'Лаборатория 106', 'Сети', 'Попов Б.Б.', 22, true, 2, 1);

UPDATE laboratories SET floor = 2 WHERE floor IS NULL;

INSERT INTO schedule (group_number, lab_number, discipline, day_of_week, pair_number)
VALUES
('ИС-31', 104, 'Базы данных', 'Среда', 5),
('ИС-32', 106, 'Сети', 'Среда', 5),
('ИС-33', 106, 'Физика', 'Вторник', 3),
('ИС-34', 104, 'Электроника', 'Вторник', 1),
('ИС-35', 106, 'Информатика', 'Понедельник', 2);

-- 1. Лаборатории 1 этажа с проектором и числом мест больше 20
SELECT * FROM laboratories
WHERE floor = 1 AND has_projector = true AND workplaces_count > 20;

-- 2. Дни недели и пары, на которых занята лаборатория 106
SELECT day_of_week, pair_number
FROM schedule
WHERE lab_number = 106;

-- 3. Создать таблицу с данными из таблицы "расписание"
SELECT * INTO schedule_106
FROM schedule
WHERE lab_number = 106;

-- 4. Добавить расписание всех лабораторий 1 этажа (INSERT SELECT)
INSERT INTO schedule_106
SELECT s.*
FROM schedule s
JOIN laboratories l ON l.lab_number = s.lab_number
WHERE l.floor = 1 AND s.lab_number <> 106;

-- 5. На 5 паре поменять местами лаборатории 104 и 106
UPDATE schedule_106
SET lab_number = CASE
    WHEN lab_number = 104 THEN 106
    WHEN lab_number = 106 THEN 104
END
WHERE pair_number = 5 AND lab_number IN (104, 106);

-- 6. Удалить все занятия во вторник
DELETE FROM schedule_106
WHERE day_of_week = 'Вторник';

-- 7. Количество лабораторий на каждой кафедре с проектором и без
SELECT department_number,
       has_projector,
       COUNT(*) AS labs_count
FROM laboratories
GROUP BY department_number, has_projector
ORDER BY department_number, has_projector;