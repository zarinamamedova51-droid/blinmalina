-- УП 11.01 — Тест №3: Сверка данных
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Считает количество строк в таблицах. Выполняется на оригинальной и 
-- восстановленной базе, результаты сравниваются через diff.

SET search_path TO service_center, public;

SELECT 'clients' AS t, COUNT(*) FROM clients
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_services', COUNT(*) FROM order_services;