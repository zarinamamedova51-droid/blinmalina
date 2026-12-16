-- УП 11.01 — Роли и права доступа

SET search_path TO service_center, public;

REVOKE ALL ON DATABASE service_center FROM PUBLIC;
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'operator') THEN
        CREATE ROLE operator LOGIN NOINHERIT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'observer') THEN
        CREATE ROLE observer LOGIN NOINHERIT;
    END IF;
END $$;

GRANT CONNECT ON DATABASE service_center TO operator, observer;
GRANT USAGE ON SCHEMA service_center TO operator, observer;

GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO operator, observer;

GRANT INSERT, UPDATE ON orders, order_services TO operator;

GRANT USAGE ON ALL SEQUENCES IN SCHEMA service_center TO operator;