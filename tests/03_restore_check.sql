-- tests/03_restore_check.sql · Сверка исходной и восстановленной базы (A12).
--   psql -d service_center       -f tests/03_restore_check.sql > orig.txt
--   psql -d service_center_test -f tests/03_restore_check.sql > restored.txt
--   diff orig.txt restored.txt   -> различий быть не должно
-- Имена — последние (схема sc, шесть таблиц, индексы idx_*).

SELECT table_schema, table_name FROM information_schema.tables WHERE table_schema='sc' ORDER BY table_name;
SELECT conname, contype FROM pg_constraint WHERE connamespace::regnamespace::text='sc' ORDER BY conname;
SELECT indexname FROM pg_indexes WHERE schemaname='sc' ORDER BY indexname;
SELECT 'clients' AS t, count(*) FROM sc.clients UNION ALL
 SELECT 'devices', count(*) FROM sc.devices UNION ALL
 SELECT 'employees', count(*) FROM sc.employees UNION ALL
 SELECT 'services', count(*) FROM sc.services UNION ALL
 SELECT 'orders', count(*) FROM sc.orders UNION ALL
 SELECT 'order_services', count(*) FROM sc.order_services;