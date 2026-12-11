-- ==============================================================================
-- УП 11.01 — Скрипт №6: Нагрузочное тестирование
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Генерация большого объема данных (1000+ записей) для проверки 
-- производительности запросов и работы индексов.
-- ==============================================================================

SET search_path TO service_center, public;

-- Генерация 500 устройств
INSERT INTO devices (client_id, type, brand, model, serial) SELECT (i % 6) + 1, 'Смартфон', 'Generic', 'Model X', 'SN-GEN-' || i FROM generate_series(1, 500) i;

-- Генерация 1000 заказов
INSERT INTO orders (device_id, employee_id, order_date, status) SELECT (i % 500) + 9, (i % 5) + 1, CURRENT_DATE - (i % 30), 'completed' FROM generate_series(1, 1000) i;

-- Генерация 2000 позиций заказов
INSERT INTO order_services (order_id, service_id, quantity, price_at_order) SELECT (i % 1000) + 11, (i % 7) + 1, 1, 1000.00 FROM generate_series(1, 2000) i;