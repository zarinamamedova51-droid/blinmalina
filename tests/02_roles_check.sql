-- tests/02_roles_check.sql · Проверка прав ОТДЕЛЬНЫМИ подключениями:
--   psql -h localhost -U sc_operator -d service_center -e -f tests/02_roles_check.sql
--   psql -h localhost -U sc_viewer   -d service_center -e -f tests/02_roles_check.sql
-- Разрешённое проходит, запрещённое падает отказом в доступе.
-- Имена таблиц/полей — как в последней схеме. Фактический вывод — в evidence/roles_check.txt.

-- Оператор, разрешённое: SELECT рабочих таблиц
SELECT count(*) FROM sc.clients;
SELECT count(*) FROM sc.orders;
SELECT count(*) FROM sc.order_services;

-- Оператор, разрешённое: INSERT и UPDATE заказов и позиций (тестовая строка, не основной набор)
INSERT INTO sc.orders (device_id, employee_id, order_date, status)
VALUES (1, 1, CURRENT_DATE, 'accepted');
UPDATE sc.order_services SET quantity = 1 WHERE order_id = 1 AND service_id = 1;

-- Оператор, запрещённое: DELETE (обязан упасть)
DELETE FROM sc.order_services WHERE order_id = 1 AND service_id = 1;

-- Оператор, запрещённое: DDL / изменение справочника / управление ролями (обязан упасть)
DROP TABLE sc.clients;
UPDATE sc.services SET current_price = 0 WHERE id = 1;
CREATE ROLE hacker;

-- Наблюдатель: SELECT всех рабочих таблиц проходит
SELECT count(*) FROM sc.clients;
SELECT count(*) FROM sc.devices;

-- Наблюдатель: INSERT/UPDATE/DELETE запрещены (обязан упасть)
INSERT INTO sc.clients (full_name, phone) VALUES ('Тест', '+79009990088');
UPDATE sc.orders SET status = 'cancelled' WHERE id = 1;
DELETE FROM sc.clients WHERE phone = '+79009990088';