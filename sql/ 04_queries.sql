-- sql/04_queries.sql · День 02 · Обязательные запросы Q01-Q10
-- Объекты — шесть таблиц схемы sc. У каждого запроса комментарий назначения;
-- средства по ТЗ (раздел 7) указаны в блоке. Параметры — литералы («параметр»).

-- Q01 · Активные заказы за период, сортировка по дате. WHERE, ORDER BY.
--      Активные = принятые и выполняемые (не завершённые и не отменённые).
SELECT o.id, o.order_date, o.status, c.full_name AS client, d.type AS device_type
FROM sc.orders o
JOIN sc.devices d ON d.id = o.device_id
JOIN sc.clients c ON c.id = d.client_id
WHERE o.status IN ('accepted','in_progress')
  AND o.order_date BETWEEN '2026-11-01' AND '2026-12-31'   -- параметр (период)
ORDER BY o.order_date;

-- Q02 · Клиент или устройство по части имени/наименования. ILIKE.
SELECT id, full_name, phone FROM sc.clients
WHERE full_name ILIKE '%петрова%' OR phone ILIKE '%0002%';   -- параметр (часть строки)

SELECT id, type, brand, model FROM sc.devices
WHERE brand ILIKE '%lbook%' OR model ILIKE '%air%';          -- параметр

-- Q03 · Заказы с данными клиента, устройства и ответственного сотрудника.
--      Средства: JOIN не менее трёх таблиц (здесь четыре таблицы схемы).
SELECT o.id, o.order_date, o.status,
       c.full_name AS client,
       d.type || ' ' || d.brand || ' ' || d.model AS device,
       e.full_name AS responsible_employee
FROM sc.orders o
JOIN sc.devices   d ON d.id = o.device_id
JOIN sc.clients   c ON c.id = d.client_id
JOIN sc.employees e ON e.id = o.employee_id
ORDER BY o.id;

-- Q04 · Все клиенты, включая без заказов, с количеством заказов. LEFT JOIN, COUNT, GROUP BY.
--      Клиент 20 (Исакова) обязан вернуться с orders_count = 0.
SELECT c.id, c.full_name, count(o.id) AS orders_count
FROM sc.clients c
LEFT JOIN sc.devices d ON d.client_id = c.id
LEFT JOIN sc.orders  o ON o.device_id = d.id
GROUP BY c.id, c.full_name
ORDER BY orders_count, c.id;

-- Q05 · Стоимость каждого заказа с учётом количества и цены позиций. SUM, GROUP BY.
--      Цена берётся из price_at_order (зафиксирована на момент оформления).
SELECT o.id, o.order_date, o.status,
       coalesce(sum(os.quantity * os.price_at_order), 0) AS total_cost
FROM sc.orders o
LEFT JOIN sc.order_services os ON os.order_id = o.id
GROUP BY o.id, o.order_date, o.status
ORDER BY o.id;

-- Q06 · Сотрудники с >= N завершённых заказов. GROUP BY, HAVING.
--      Порог — параметр (здесь 2). Сотрудник 5 (Фёдорова) обязан НЕ вернуться (0 завершённых).
SELECT e.id, e.full_name, count(o.id) AS completed_orders
FROM sc.employees e
JOIN sc.orders o ON o.employee_id = e.id AND o.status = 'completed'
GROUP BY e.id, e.full_name
HAVING count(o.id) >= 2     -- параметр (порог)
ORDER BY completed_orders DESC;

-- Q07 · Заказы дороже средней стоимости заказов с позициями. CTE + агрегирование.
WITH order_totals AS (
    SELECT os.order_id, sum(os.quantity * os.price_at_order) AS total
    FROM sc.order_services os
    GROUP BY os.order_id
)
SELECT o.id, ot.total
FROM sc.orders o
JOIN order_totals ot ON ot.order_id = o.id
WHERE ot.total > (SELECT avg(total) FROM order_totals)
ORDER BY ot.total DESC;

-- Q08 · Просроченные незавершённые заказы. Сравнение дат + фильтр статуса.
--      Просрочен = плановая дата раньше сегодня; статус не завершён и не отменён.
--      Результат зависит от CURRENT_DATE — факт в evidence/queries_output.txt на день прогона.
SELECT o.id, o.order_date, o.planned_end_date, o.status, c.full_name AS client
FROM sc.orders o
JOIN sc.devices d ON d.id = o.device_id
JOIN sc.clients c ON c.id = d.client_id
WHERE o.planned_end_date < CURRENT_DATE
  AND o.status NOT IN ('completed','cancelled')
ORDER BY o.planned_end_date;

-- Q09 · Наиболее востребованные услуги с ограничением количества строк. JOIN, GROUP BY, ORDER BY, LIMIT.
SELECT s.id, s.name, count(os.order_id) AS times_used, sum(os.quantity) AS total_qty
FROM sc.services s
JOIN sc.order_services os ON os.service_id = s.id
GROUP BY s.id, s.name
ORDER BY times_used DESC, total_qty DESC
LIMIT 5;    -- параметр (сколько строк)

-- Q10 · Сводка за месяц: количество по статусам и стоимость завершённых. CASE.
--       Месяц — параметр (здесь декабрь 2026). Эквивалент на FILTER — в комментарии ниже.
SELECT
    count(*)                                     AS orders_total,
    count(CASE WHEN o.status='accepted'    THEN 1 END) AS accepted,
    count(CASE WHEN o.status='in_progress' THEN 1 END) AS in_progress,
    count(CASE WHEN o.status='completed'   THEN 1 END) AS completed,
    count(CASE WHEN o.status='cancelled'   THEN 1 END) AS cancelled,
    coalesce(sum(CASE WHEN o.status='completed' THEN os.quantity * os.price_at_order END), 0) AS completed_total_cost
FROM sc.orders o
LEFT JOIN sc.order_services os ON os.order_id = o.id
WHERE o.order_date >= '2026-12-01' AND o.order_date < '2027-01-01';   -- параметр (месяц)
-- эквивалент на FILTER (PostgreSQL 9.4+): count(*) FILTER (WHERE status='accepted') ...