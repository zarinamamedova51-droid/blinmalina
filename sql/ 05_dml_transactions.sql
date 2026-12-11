-- ==============================================================================
-- УП 11.01 — Скрипт №5: Транзакции (DML)
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Демонстрация создания заказа, его завершения, удаления (с каскадом) 
-- и отката изменений. Показывает понимание принципов ACID.
-- Используется psql-переменная \gset для передачи ID.
-- ==============================================================================

SET search_path TO service_center, public;

-- D01: Создание нового заказа и добавление услуг (COMMIT)
-- Гарантирует, что заказ не будет создан без позиций.
BEGIN;
INSERT INTO orders (device_id, employee_id, order_date, status) VALUES (1, 3, CURRENT_DATE, 'accepted') RETURNING id \gset new_order_
INSERT INTO order_services (order_id, service_id, quantity, price_at_order) VALUES (:new_order_id, 1, 1, 800.00), (:new_order_id, 4, 1, 1500.00);
COMMIT;

-- D02: Завершение заказа (обновление статуса и даты)
BEGIN;
UPDATE orders SET status = 'completed', actual_end_date = CURRENT_DATE WHERE id = :new_order_id;
COMMIT;

-- D03: Удаление заказа (позиции удалятся каскадно)
BEGIN;
DELETE FROM orders WHERE id = :new_order_id;
COMMIT;

-- D04: Откат изменений (ROLLBACK)
-- Демонстрация того, что при ошибке данные не меняются.
BEGIN;
UPDATE clients SET email = 'temp@example.com' WHERE id = 1;
ROLLBACK;