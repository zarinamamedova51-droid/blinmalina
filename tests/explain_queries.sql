-- tests/explain_queries.sql · Два запроса для EXPLAIN (ANALYZE, BUFFERS) — планы ДО и ПОСЛЕ индексов.
-- Те же запросы, те же условия и данные в обоих прогонах; результаты выборок обязаны совпасть.
-- Имена полей — последние (status, order_date, planned_end_date).

-- Q01 · Активные заказы за период с сортировкой по дате (I03 — составной статус+дата).
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, o.order_date, o.status, c.full_name AS client
FROM sc.orders o
JOIN sc.clients c ON c.id = (SELECT d.client_id FROM sc.devices d WHERE d.id = o.device_id)
WHERE o.status IN ('accepted','in_progress')
  AND o.order_date BETWEEN '2026-11-01' AND '2026-12-31'
ORDER BY o.order_date;

-- Q08 · Просроченные незавершённые заказы (I02 — дата; I03 помогает фильтру/сортировке)
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, o.order_date, o.planned_end_date, o.status
FROM sc.orders o
WHERE o.planned_end_date < CURRENT_DATE
  AND o.status NOT IN ('completed','cancelled')
ORDER BY o.planned_end_date;