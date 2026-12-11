-- ==============================================================================
-- УП 11.01 — Тест №4: Замер производительности
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Показывает план выполнения запросов. Используется для доказательства 
-- эффективности созданных индексов (Seq Scan меняется на Index Scan).
-- ==============================================================================

SET search_path TO service_center, public;

EXPLAIN ANALYZE SELECT * FROM orders WHERE status = 'completed';
EXPLAIN ANALYZE SELECT * FROM orders o JOIN devices d ON o.device_id = d.id WHERE d.brand = 'Apple';