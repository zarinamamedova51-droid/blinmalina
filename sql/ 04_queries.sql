-- Активные заказы за период, сортировка по дате. WHERE, ORDER BY.
SELECT o.id, o.order_date, o.status, c.full_name AS client, d.type AS device_type
FROM sc.orders o
JOIN sc.devices d ON d.id = o.device_id
JOIN sc.clients c ON c.id = d.client_id
WHERE o.status IN ('accepted','in_progress')
  AND o.order_date BETWEEN '2026-11-01' AND '2026-12-31'
ORDER BY o.order_date;

-- Клиент или устройство по части имени/наименования. ILIKE.
SELECT id, full_name, phone FROM sc.clients
WHERE full_name ILIKE '%петрова%' OR phone ILIKE '%0002%';
SELECT id, type, brand, model FROM sc.devices
WHERE brand ILIKE '%lbook%' OR model ILIKE '%air%';

-- Заказы с данными клиента, устройства и сотрудника. JOIN четырёх таблиц диаграммы.
SELECT o.id, o.order_date, o.status,
       c.full_name AS client,
       d.type || ' ' || d.brand || ' ' || d.model AS device,
       e.full_name AS responsible_employee
FROM sc.orders o
JOIN sc.devices   d ON d.id = o.device_id
JOIN sc.clients   c ON c.id = d.client_id
JOIN sc.employees e ON e.id = o.employee_id
ORDER BY o.id;

-- Все клиенты, включая без заказов, с количеством заказов. LEFT JOIN, COUNT, GROUP BY.
SELECT c.id, c.full_name, count(o.id) AS orders_count
FROM sc.clients c
LEFT JOIN sc.devices d ON d.client_id = c.id
LEFT JOIN sc.orders  o ON o.device_id = d.id
GROUP BY c.id, c.full_name
ORDER BY orders_count, c.id;

-- Стоимость каждого заказа по позициям. SUM, GROUP BY.
SELECT o.id, o.order_date, o.status,
       coalesce(sum(os.quantity * os.price_at_order), 0) AS total_cost
FROM sc.orders o
LEFT JOIN sc.order_services os ON os.order_id = o.id
GROUP BY o.id, o.order_date, o.status
ORDER BY o.id;

-- Сотрудники с >= N завершённых заказов. GROUP BY, HAVING.
SELECT e.id, e.full_name, count(o.id) AS completed_orders
FROM sc.employees e
JOIN sc.orders o ON o.employee_id = e.id AND o.status = 'completed'
GROUP BY e.id, e.full_name
HAVING count(o.id) >= 2
ORDER BY completed_orders DESC;

-- Заказы дороже средней стоимости заказов с позициями. CTE + агрегирование.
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

-- Просроченные незавершённые заказы. Сравнение дат + фильтр статуса.
SELECT o.id, o.order_date, o.planned_end_date, o.status, c.full_name AS client
FROM sc.orders o
JOIN sc.devices d ON d.id = o.device_id
JOIN sc.clients c ON c.id = d.client_id
WHERE o.planned_end_date < CURRENT_DATE
  AND o.status NOT IN ('completed','cancelled')
ORDER BY o.planned_end_date;

-- Наиболее востребованные услуги. JOIN, GROUP BY, ORDER BY, LIMIT.
SELECT s.id, s.name, count(os.order_id) AS times_used, sum(os.quantity) AS total_qty
FROM sc.services s
JOIN sc.order_services os ON os.service_id = s.id
GROUP BY s.id, s.name
ORDER BY times_used DESC, total_qty DESC
LIMIT 5;

-- Сводка за месяц: количество по статусам и стоимость завершённых. CASE.
SELECT
    count(*)                                     AS orders_total,
    count(CASE WHEN o.status='accepted'    THEN 1 END) AS accepted,
    count(CASE WHEN o.status='in_progress' THEN 1 END) AS in_progress,
    count(CASE WHEN o.status='completed'   THEN 1 END) AS completed,
    count(CASE WHEN o.status='cancelled'   THEN 1 END) AS cancelled,
    coalesce(sum(CASE WHEN o.status='completed' THEN os.quantity * os.price_at_order END), 0) AS completed_total_cost
FROM sc.orders o
LEFT JOIN sc.order_services os ON os.order_id = o.id
WHERE o.order_date >= '2026-12-01' AND o.order_date < '2027-01-01';