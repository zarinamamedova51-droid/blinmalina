-- УП 11.01 — Запросы Q01–Q10

SET search_path TO service_center, public;

-- Q01: поиск клиента по части имени
SELECT id, full_name, phone
FROM clients
WHERE full_name ILIKE '%Иван%';

-- Q02: поиск устройства по части модели или серийного номера
SELECT id, brand, model, serial
FROM devices
WHERE model ILIKE '%Model1%' OR serial ILIKE '%SN-000%';

-- Q03: список услуг с ценой выше средней
SELECT id, name, current_price
FROM services
WHERE current_price > (SELECT AVG(current_price) FROM services);

-- Q04: сотрудники с заданным числом завершённых заказов (например, >= 2)
SELECT e.id, e.full_name, COUNT(o.id) AS completed_cnt
FROM employees e
LEFT JOIN orders o
       ON o.employee_id = e.id
      AND o.status = 'completed'
GROUP BY e.id, e.full_name
HAVING COUNT(o.id) >= 2;

-- Q05: заказы дороже средней стоимости
SELECT o.id, SUM(os.quantity * os.price_at_order) AS total
FROM orders o
JOIN order_services os ON os.order_id = o.id
GROUP BY o.id
HAVING SUM(os.quantity * os.price_at_order) > (
    SELECT AVG(total)
    FROM (
        SELECT SUM(os2.quantity * os2.price_at_order) AS total
        FROM orders o2
        JOIN order_services os2 ON os2.order_id = o2.id
        GROUP BY o2.id
    ) sub
);

-- Q06: месячная сводка по статусам и стоимости завершённых заказов
SELECT status,
       COUNT(*) AS orders_cnt,
       COALESCE(SUM(CASE WHEN status = 'completed' THEN total END), 0) AS completed_sum
FROM (
    SELECT o.id, o.status, SUM(os.quantity * os.price_at_order) AS total
    FROM orders o
    LEFT JOIN order_services os ON os.order_id = o.id
    WHERE o.order_date BETWEEN '2026-01-01' AND '2026-01-31'
    GROUP BY o.id, o.status
) sub
GROUP BY status;

-- Q07: клиенты без заказов
SELECT c.id, c.full_name
FROM clients c
LEFT JOIN devices d ON d.client_id = c.id
LEFT JOIN orders o ON o.device_id = d.id
WHERE o.id IS NULL;

-- Q08: сотрудники без заказов
SELECT e.id, e.full_name
FROM employees e
LEFT JOIN orders o ON o.employee_id = e.id
WHERE o.id IS NULL;

-- Q09: топ-3 устройства по числу заказов
SELECT d.id, d.serial, COUNT(o.id) AS orders_cnt
FROM devices d
JOIN orders o ON o.device_id = d.id
GROUP BY d.id, d.serial
ORDER BY orders_cnt DESC
LIMIT 3;

-- Q10: активные заказы
SELECT o.id, d.serial, o.status, o.order_date
FROM orders o
JOIN devices d ON d.id = o.device_id
WHERE o.status IN ('accepted','in_progress');