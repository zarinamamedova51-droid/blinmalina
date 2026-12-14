-- УП 11.01 — EXPLAIN (ANALYZE, BUFFERS) до и после индексов

SET search_path TO service_center, public;

EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, d.serial, e.full_name, o.order_date
FROM orders o
JOIN devices d ON d.id = o.device_id
JOIN employees e ON e.id = o.employee_id
WHERE o.status IN ('accepted','in_progress')
  AND o.order_date BETWEEN '2026-01-01' AND '2026-06-30';

EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, SUM(os.quantity * os.price_at_order) AS total
FROM orders o
JOIN order_services os ON os.order_id = o.id
WHERE o.order_date BETWEEN '2026-01-01' AND '2026-06-30'
GROUP BY o.id
HAVING SUM(os.quantity * os.price_at_order) > 3000;