CREATE ROLE sc_operator WITH LOGIN;   -- оператор
CREATE ROLE sc_viewer   WITH LOGIN;   -- наблюдатель
-- Владелец объектов — текущая учётная запись учащегося (не роль приложения).

GRANT CONNECT ON DATABASE service_center TO sc_operator;
GRANT USAGE ON SCHEMA sc TO sc_operator;
GRANT SELECT ON ALL TABLES IN SCHEMA sc TO sc_operator;
GRANT INSERT, UPDATE ON sc.orders, sc.order_services TO sc_operator;
GRANT USAGE ON SEQUENCE sc.orders_id_seq, sc.order_services_order_id_seq TO sc_operator;

GRANT CONNECT ON DATABASE service_center TO sc_viewer;
GRANT USAGE ON SCHEMA sc TO sc_viewer;
GRANT SELECT ON ALL TABLES IN SCHEMA sc TO sc_viewer;

REVOKE ALL ON DATABASE service_center FROM PUBLIC;
REVOKE ALL ON SCHEMA sc FROM PUBLIC;
-- Ни оператор, ни наблюдатель не владеют объектами, не SUPERUSER/CREATEDB/CREATEROLE,
-- не наследуют повышенных прав (проверка отдельными подключениями — A10/A11).
-- Пароль: назначается локально учащимся вне публикуемых файлов (здесь — только комментарий).