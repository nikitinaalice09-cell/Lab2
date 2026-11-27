-- 1. Выбрать все лаборатории 1 этажа, в которых есть проектное оборудование и число мест больше 20.
SELECT *
FROM laboratories
WHERE floor = 1
  AND has_projector = true
  AND workplaces_count > 20;

-- 2. Выбрать дни недели и номера пар, на которых 106 лаборатория занята.
SELECT day_of_week, pair_number
FROM schedule
WHERE lab_number = 106;

-- 3. Создать таблицу, содержащую данные 2 запроса с указанием данных из таблицы «расписание».
SELECT *
INTO schedule_106
FROM schedule
WHERE lab_number = 106;

-- 4. Добавить в созданную таблицу расписание для всех лабораторий 1 этажа.
INSERT INTO schedule_106
SELECT s.*
FROM schedule s
JOIN laboratories l ON l.lab_number = s.lab_number
WHERE l.floor = 1
  AND NOT EXISTS (
      SELECT 1
      FROM schedule_106 u
      WHERE u.group_number = s.group_number
        AND u.lab_number = s.lab_number
        AND u.discipline = s.discipline
        AND u.day_of_week = s.day_of_week
        AND u.pair_number = s.pair_number
  )
RETURNING *;

-- Проверка содержимого таблицы после выполнения запроса:
SELECT * FROM schedule_106;

-- 5. В созданной таблице для всех занятий, проводимых на 5 паре, поменять местами 104 и 106 лаборатории.
UPDATE schedule_106
SET lab_number = CASE
    WHEN lab_number = 104 THEN 106
    WHEN lab_number = 106 THEN 104
END
WHERE pair_number = 5
  AND lab_number IN (104, 106);

-- 6. Из созданной таблицы удалить все записи для занятий, проводимых во вторник.
DELETE FROM schedule_106
WHERE day_of_week = 'Вторник';

-- 7. Посчитать количество лабораторий на каждой кафедре, оснащённых проектным оборудованием и без него.
SELECT 
    department_number,
    COUNT(*) FILTER (WHERE has_projector = true) AS with_projector,
    COUNT(*) FILTER (WHERE has_projector = false OR has_projector IS NULL) AS without_projector
FROM laboratories
GROUP BY department_number
ORDER BY department_number;
