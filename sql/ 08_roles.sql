--  FK, используемый при соединении заказов и позиций (Q03, Q05, Q09).
CREATE INDEX idx_order_services_order_id ON sc.order_services (order_id);

--  Селективное условие по дате (Q01, Q08, Q10).
CREATE INDEX idx_orders_order_date ON sc.orders (order_date);

-- Составной (два поля), запрос с фильтрацией и сортировкой (Q01: статус+дата).
CREATE INDEX idx_orders_status_order_date ON sc.orders (status, order_date);

-- Перед созданием: проверить отсутствие дубликатов (pg_indexes).
-- После создания: ANALYZE sc.orders; ANALYZE sc.order_services;