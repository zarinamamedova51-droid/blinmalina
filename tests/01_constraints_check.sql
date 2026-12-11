-- ==============================================================================
-- УП 11.01 — Тест №1: Негативные тесты
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Скрипт намеренно нарушает ограничения БД. Каждая команда должна 
-- завершиться ошибкой (ERROR), что докажет надежность ограничений.
-- ==============================================================================

SET search_path TO service_center, public;

-- 1. Нарушение UNIQUE (дубль телефона)
INSERT INTO clients (full_name, phone) VALUES ('Тест', '+79001112233');

-- 2. Нарушение UNIQUE (дубль серийника)
INSERT INTO devices (client_id, type, serial) VALUES (1, 'Тест', 'SN-SAM-9910');

-- 3. Нарушение RESTRICT (удаление клиента с устройствами)
DELETE FROM clients WHERE id = 1;

-- 4. Нарушение CHECK (несуществующий статус)
INSERT INTO orders (device_id, employee_id, order_date, status) VALUES (1, 1, CURRENT_DATE, 'unknown');

-- 5. Нарушение CHECK (завершение без даты)
INSERT INTO orders (device_id, employee_id, order_date, status) VALUES (1, 1, CURRENT_DATE, 'completed');

-- 6. Нарушение CHECK (количество 0)
INSERT INTO order_services (order_id, service_id, quantity, price_at_order) VALUES (1, 1, 0, 1000.00);