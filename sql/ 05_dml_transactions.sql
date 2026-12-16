-- УП 11.01 — Транзакции D01–D04

SET search_path TO service_center, public;

BEGIN;
INSERT INTO orders (device_id, employee_id, order_date, planned_end_date, status)
VALUES (1, 2, CURRENT_DATE, CURRENT_DATE + 5, 'accepted')
RETURNING id \gset new_order_

INSERT INTO order_services (order_id, service_id, quantity, price_at_order)
VALUES (:new_order_id, 1, 1, 800.00),
       (:new_order_id, 4, 1, 1500.00);
COMMIT;

BEGIN;
UPDATE orders
SET status = 'completed',
    actual_end_date = CURRENT_DATE
WHERE id = :new_order_id;
COMMIT;

BEGIN;
DELETE FROM orders
WHERE id = :new_order_id;
COMMIT;

BEGIN;
UPDATE clients
SET email = 'temp@example.com'
WHERE id = 1;
ROLLBACK;