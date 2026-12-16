-- УП 11.01 — Создание базы данных
-- Выполнять вручную в базе postgres.
-- Автоматический DROP DATABASE убран.

CREATE DATABASE service_center
    WITH TEMPLATE = template0
         ENCODING = 'UTF8'
         LC_COLLATE = 'C'
         LC_CTYPE = 'C';