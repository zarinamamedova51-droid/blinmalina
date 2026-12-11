-- sql/08_roles.sql · День 04 · Роли оператора и наблюдателя (уникальные имена на общем сервере)
-- Пароли задаются ЛОКАЛЬНО после выполнения этого файла через интерактивный \password
-- (psql передаёт серверу только хеш; команда не остаётся в истории с паролем).
-- В SQL-файлах, README и резервной копии паролей нет. Порядок назначения — README, «Пароли».

-- Две прикладные роли. Объектами не владеют.
CREATE ROLE sc_operator WITH LOGIN;   -- оператор
CREATE ROLE sc_viewer   WITH LOGIN;   -- наблюдатель

-- Владелец базы и объектов — текущая учётная запись выполнения скриптов (роль приложения это не она).
-- Ей нужны CREATEDB (для 01) и CREATEROLE (для этого файла).
-- На общем учебном сервере роль-владелец и полномочия предоставляет преподаватель.

-- Оператор (A10): подключение, USAGE схемы, SELECT рабочих таблиц;
-- INSERT и UPDATE заказов и их позиций; USAGE последовательностей, нужный для вставки.
GRANT CONNECT ON DATABASE service_center TO sc_operator;
GRANT USAGE ON SCHEMA sc TO sc_operator;
GRANT SELECT ON ALL TABLES IN SCHEMA sc TO sc_operator;
GRANT INSERT, UPDATE ON sc.orders, sc.order_services TO sc_operator;
GRANT USAGE ON SEQUENCE sc.orders_id_seq, sc.order_services_order_id_seq TO sc_operator;

-- Наблюдатель (A11): подключение, USAGE схемы, SELECT всех рабочих таблиц.
GRANT CONNECT ON DATABASE service_center TO sc_viewer;
GRANT USAGE ON SCHEMA sc TO sc_viewer;
GRANT SELECT ON ALL TABLES IN SCHEMA sc TO sc_viewer;

-- Снять лишнее, включая права PUBLIC в пределах собственной базы и схемы.
REVOKE ALL ON DATABASE service_center FROM PUBLIC;
REVOKE ALL ON SCHEMA sc FROM PUBLIC;
-- (права на отдельные таблицы PUBLIC не выдавались — GRANT выше только ролям;
--  для полноты при необходимости: REVOKE ALL ON ALL TABLES IN SCHEMA sc FROM PUBLIC; — не требуется, ничего не выдано)

-- Ни оператор, ни наблюдатель: не SUPERUSER, не CREATEDB, не CREATEROLE, не REPLICATION/BYPASSRLS,
-- повышенных прав не наследуют (по умолчанию NOINHERIT), объектами не владеют.
-- Запрещённые операции (DELETE, DDL, изменение справочников, управление ролями) проверяются
-- ОТДЕЛЬНЫМИ подключениями под каждой ролью (tests/02_roles_check.sql) — A10/A11.
-- Пароль: psql -h localhost -U <владелец> -d service_center
--          \password sc_operator
--          \password sc_viewer
-- (команда и порядок — в README; сам пароль нигде не пишется)