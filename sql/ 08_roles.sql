-- ==============================================================================
-- УП 11.01 — Скрипт №8: Разграничение прав доступа (Роли)
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Создание ролей operator и observer. 
-- Реализация принципа наименьших привилегий (Least Privilege).
-- ==============================================================================

SET search_path TO service_center, public;

-- Запрещаем доступ всем по умолчанию
REVOKE ALL ON DATABASE service_center_mamedova FROM PUBLIC;
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;

-- Создаем роли (если не существуют)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'mamedova_operator') THEN
        CREATE ROLE mamedova_operator LOGIN NOINHERIT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'mamedova_observer') THEN
        CREATE ROLE mamedova_observer LOGIN NOINHERIT;
    END IF;
END $$;

-- Права на подключение и чтение обеим ролям
GRANT CONNECT ON DATABASE service_center_mamedova TO mamedova_operator, mamedova_observer;
GRANT USAGE ON SCHEMA service_center TO mamedova_operator, mamedova_observer;
GRANT SELECT ON ALL TABLES IN SCHEMA service_center TO mamedova_operator, mamedova_observer;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA service_center TO mamedova_operator;

-- Оператор может изменять заказы и позиции
GRANT INSERT, UPDATE ON orders, order_services TO mamedova_operator;