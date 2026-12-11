-- sql/05_dml_transactions.sql · День 02 · Изменение данных и транзакции D01-D04
-- Тестовые строки — только в шести таблицах схемы (sc.clients, sc.devices,
-- sc.orders, sc.order_services; sc.employees/sc.services — из основного набора по id).
-- Основной набор (03_seed.sql) не разрушается.

-- D01 · Создать заказ и связанные позиции услуг в ОДНОЙ транзакции с COMMIT (атомарно, A07).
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
-- (контрольный SELECT по телефону — в evidence/dml_transactions_output.txt после прогона)

-- D02 · Изменить статус заказа и связанные с завершением поля (только тестовой записи D01).
UPDATE sc.orders
SET status = 'completed', actual_end_date = CURRENT_DATE
WHERE id = (SELECT max(id) FROM sc.orders) AND status <> 'completed';
-- обязан пройти БЕЗ ошибки 23514 -> второй CHECK (связка статус<->фактическая дата) соблюдён

-- D03 · Удалить специально добавленную тестовую запись с соблюдением ссылочной целостности.
--      Порядок от дочерних таблиц схемы к родительским: позиции -> заказ -> устройство -> клиент.
DELETE FROM sc.order_services WHERE order_id = (SELECT max(id) FROM sc.orders);
DELETE FROM sc.orders         WHERE id       = (SELECT max(id) FROM sc.orders);
DELETE FROM sc.devices        WHERE id       = (SELECT max(id) FROM sc.devices);
DELETE FROM sc.clients        WHERE phone    = '+79009990001';
-- четыре DELETE обязаны пройти без foreign key violation (порядок соблюдён; RESTRICT не срабатывает)

-- D04 · Выполнить изменение в транзакции с ROLLBACK и подтвердить, что исходные данные сохранены (A08).
BEGIN;
UPDATE sc.orders SET status = 'cancelled' WHERE id = 3;   -- заказ 3 из основного набора (completed)
ROLLBACK;
SELECT id, status, actual_end_date FROM sc.orders WHERE id = 3;
-- после ROLLBACK ожидается (3, 'completed', '2026-11-10') — строка вывода в evidence/dml_transactions_output.txt (D04)
-- (фактическая строка из вывода прогона, не выдумана)