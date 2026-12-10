-- Заказ + позиции в ОДНОЙ транзакции с COMMIT (атомарно, A07).
BEGIN;
INSERT INTO sc.clients (full_name, phone) VALUES ('Тестов Тест Тестович', '+79009990001');
INSERT INTO sc.devices (client_id, type, brand, model)
VALUES (currval('sc.clients_id_seq'), 'смартфон', 'TestBrand', 'TestModel');
INSERT INTO sc.orders (device_id, employee_id, order_date, status)
VALUES (currval('sc.devices_id_seq'), 1, CURRENT_DATE, 'accepted');
INSERT INTO sc.order_services (order_id, service_id, quantity, price_at_order)
VALUES (currval('sc.orders_id_seq'), 1, 1, 500.00),
       (currval('sc.orders_id_seq'), 3, 2, 1800.00);
COMMIT;
-- после COMMIT: клиент, устройство, заказ и две позиции обязаны сохраниться

--  Статус + поля завершения (только тестовой записи D01).
UPDATE sc.orders
SET status = 'completed', actual_end_date = CURRENT_DATE
WHERE id = (SELECT max(id) FROM sc.orders) AND status <> 'completed';
-- обязан пройти БЕЗ ошибки 23514 -> блок CHECK-2 диаграммы соблюдён

--  Удаление тестовой записи, порядок от дочерних таблиц к родительским.
DELETE FROM sc.order_services WHERE order_id = (SELECT max(id) FROM sc.orders);
DELETE FROM sc.orders         WHERE id       = (SELECT max(id) FROM sc.orders);
DELETE FROM sc.devices        WHERE id       = (SELECT max(id) FROM sc.devices);
DELETE FROM sc.clients        WHERE phone    = '+79009990001';

--  Изменение в транзакции с ROLLBACK; исходные данные сохранены (A08).
BEGIN;
UPDATE sc.orders SET status = 'cancelled' WHERE id = 3;   -- заказ 3 из основного набора
ROLLBACK;
SELECT id, status, actual_end_date FROM sc.orders WHERE id = 3;
-- после ROLLBACK ожидается: (3, 'completed', '2026-11-10')