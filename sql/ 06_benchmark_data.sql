-- УП 11.01 — Нагрузочный набор
-- 10 000 заказов, для completed передаётся actual_end_date,
-- позиции привязываются к реальным ID через RETURNING.

SET search_path TO service_center, public;

-- устройства
INSERT INTO devices (client_id, type, brand, model, serial)
SELECT (i % 20) + 1, 'Смартфон', 'Generic', 'Model X', 'SN-B' || lpad(i::text, 6, '0')
FROM generate_series(1, 3000) i;

-- заказы: для completed передаём actual_end_date
CREATE TEMP TABLE new_orders AS
INSERT INTO orders (device_id, employee_id, order_date, planned_end_date, actual_end_date, status)
SELECT (i % 3000) + 31,
       (i % 5) + 1,
       DATE '2026-01-01' + (i % 300),
       DATE '2026-01-01' + (i % 300) + 7,
       CASE WHEN i % 4 = 0 THEN DATE '2026-01-01' + (i % 300) + 3 ELSE NULL END,
       CASE WHEN i % 4 = 0 THEN 'completed'
            WHEN i % 4 = 1 THEN 'in_progress'
            WHEN i % 4 = 2 THEN 'accepted'
            ELSE 'cancelled' END
FROM generate_series(1, 10000) i
RETURNING id;

-- позиции: реальные ID заказов + реальные ID услуг
INSERT INTO order_services (order_id, service_id, quantity, price_at_order)
SELECT o.id,
       (o.id % 10) + 1,
       1,
       1000.00
FROM new_orders o
CROSS JOIN generate_series(1, 2);