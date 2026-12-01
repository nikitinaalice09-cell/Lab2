
-- 1. Выбрать все лаборатории 1 этажа, в которых есть проектное оборудование
--    и число мест больше 20.
SELECT *
FROM laboratories
WHERE lab_number BETWEEN 100 AND 199
  AND has_projector = true
  AND workplaces_count > 20;

-- 2. Выбрать дни недели и номера пар, на которых 106 лаборатория занята.
SELECT DISTINCT day_of_week, pair_number
FROM schedule
WHERE lab_number = 106
ORDER BY day_of_week, pair_number;

-- 3. Создать таблицу, содержащую данные 2 запроса с указанием данных
--    из таблицы «расписание».
SELECT *
INTO schedule_106
FROM schedule
WHERE lab_number = 106;

-- 4. Добавить в созданную таблицу расписание для всех лабораторий 1 этажа
--    (Insert Select).
INSERT INTO schedule_106
SELECT s.*
FROM schedule s
WHERE s.lab_number BETWEEN 100 AND 199
  AND NOT EXISTS (
      SELECT 1
      FROM schedule_106 u
      WHERE u.group_number = s.group_number
        AND u.lab_number = s.lab_number
        AND u.day_of_week = s.day_of_week
        AND u.pair_number = s.pair_number
  );

-- 5. В созданной таблице для всех занятий, проводимых на 5 паре,
--    поменять местами 104 и 106 лаборатории (Update).
UPDATE schedule_106
SET lab_number = CASE
    WHEN lab_number = 104 THEN 106
    WHEN lab_number = 106 THEN 104
END
WHERE pair_number = 5
  AND lab_number IN (104, 106);

-- 6. Из созданной таблицы удалить все записи для занятий,
--    проводимых во вторник (Delete).
DELETE FROM schedule_106
WHERE day_of_week = 'Вторник';

-- 7. Посчитать количество лабораторий на каждой кафедре, оснащённых
--    проектным оборудованием и без него (групповой запрос).
SELECT
    department_number,
    COUNT(*) FILTER (WHERE has_projector = true) AS with_projector,
    COUNT(*) FILTER (WHERE has_projector = false) AS without_projector
FROM laboratories
GROUP BY department_number
ORDER BY department_number;

-- ПРИЛОЖЕНИЕ. Тестовые данные для проверки заданий
-- (выполняются ДО заданий 1-7)
INSERT INTO laboratories
(lab_number, lab_name, activity_type, lab_head, workplaces_count, has_projector, department_number)
VALUES
(104, 'Лаборатория 104', 'Программирование', 'Крылов А.А.', 24, true, 1),
(106, 'Лаборатория 106', 'Сети', 'Попов Б.Б.', 22, true, 2);

INSERT INTO schedule (group_number, lab_number, discipline, day_of_week, pair_number)
VALUES
('ИС-31', 104, 'Базы данных', 'Среда', 5),
('ИС-32', 106, 'Сети', 'Среда', 5),
('ИС-33', 106, 'Физика', 'Вторник', 3),
('ИС-34', 104, 'Электроника', 'Вторник', 1),
('ИС-35', 106, 'Информатика', 'Понедельник', 2);
