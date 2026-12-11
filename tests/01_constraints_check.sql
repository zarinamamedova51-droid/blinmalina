-- tests/01_constraints_check.sql · Негативные проверки ограничений — ОТДЕЛЬНО от развёртывания.
-- Каждая команда обязана завершиться отказом. Основной набор не изменяется.
-- Фактический текст каждой ошибки — в evidence/constraints_check.txt (из вывода прогона, не выдумано).

-- A03 · несуществующий обязательный внешний ключ (устройства 99999 нет)
INSERT INTO sc.orders (device_id, employee_id, order_date, status)
VALUES (99999, 1, CURRENT_DATE, 'accepted');

-- A04 · дубликат UNIQUE (телефон клиента уже есть)
INSERT INTO sc.clients (full_name, phone) VALUES ('Дубль Тест', '+79001110001');

-- A04 · дубликат UNIQUE (серийный номер устройства уже есть)
INSERT INTO sc.devices (client_id, type, brand, model, serial)
VALUES (1, 'смартфон', 'Test', 'Test', 'SN-0001');

-- A04 · нарушение CHECK статуса (пятое значение не из перечня)
INSERT INTO sc.orders (device_id, employee_id, order_date, status)
VALUES (1, 1, CURRENT_DATE, 'done');

-- A04 · нарушение CHECK связки статус<->фактическая дата (дата у незавершённого)
UPDATE sc.orders SET actual_end_date = CURRENT_DATE WHERE status <> 'completed';

-- A04 · обязательное поле (пустое ФИО клиента)
INSERT INTO sc.clients (full_name, phone) VALUES (NULL, '+79009990099');

-- A07 · RESTRICT: удаление клиента, на которого ссылаются устройства (id=1 из основного набора)
--      (у клиента 1 есть устройства -> отказ внешнего ключа; строка не удаляется, набор цел)
DELETE FROM sc.clients WHERE id = 1;