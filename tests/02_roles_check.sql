-- ==============================================================================
-- УП 11.01 — Тест №2: Проверка прав доступа
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Скрипт выполняется под разными ролями для проверки прав.
-- ==============================================================================

-- Под mamedova_operator (должно работать):
SELECT * FROM service_center.orders;

-- Под mamedova_operator (должно упасть с ошибкой прав):
DELETE FROM service_center.orders WHERE id = 10;

-- Под mamedova_observer (должно работать):
SELECT * FROM service_center.orders;

-- Под mamedova_observer (должно упасть с ошибкой прав):
INSERT INTO service_center.orders (device_id, employee_id, order_date, status) VALUES (1, 1, CURRENT_DATE, 'accepted');