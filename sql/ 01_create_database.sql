-- УП 11.01 — Создание базы данных
-- Студент: Мамедова Зарина
-- СУБД: PostgreSQL
-- 
-- Описание: 
-- Скрипт создает базу данных для сервисного центра.
-- Скрипт выполняется в служебной базе 'postgres' вне транзакции, 
-- так как команда CREATE DATABASE не может выполняться внутри BEGIN...COMMIT.
-- Кодировка UTF8 и локаль C выбраны для кроссплатформенной совместимости.

DROP DATABASE IF EXISTS service_center_mamedova;
CREATE DATABASE service_center_mamedova
    WITH TEMPLATE = template0
         ENCODING = 'UTF8'
         LC_COLLATE = 'C'
         LC_CTYPE = 'C';