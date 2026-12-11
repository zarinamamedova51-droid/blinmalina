-- ==============================================================================
-- УП 11.01 — Скрипт №2: Создание схемы и таблиц (DDL)
-- Студент: Мамедова Зарина
-- 
-- Описание:
-- Создание таблиц, первичных/внешних ключей и CHECK-ограничений.
-- Схема строго соответствует исходной ER-диаграмме.
-- Каждая таблица описывает конкретную бизнес-сущность сервисного центра.
-- ==============================================================================

CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

-- ------------------------------------------------------------------------------
-- Таблица clients (Клиенты)
-- Хранит персональные данные заказчиков. Телефон должен быть уникальным.
-- ------------------------------------------------------------------------------
CREATE TABLE clients (
    id          SERIAL PRIMARY KEY,              -- Суррогатный первичный ключ
    full_name   VARCHAR(200) NOT NULL,           -- ФИО (обязательно)
    phone       VARCHAR(32) UNIQUE NOT NULL,     -- Телефон (уникален для связи)
    email       VARCHAR(200),                    -- Email (необязательно)
    created_at  TIMESTAMP NOT NULL DEFAULT now() -- Время регистрации в системе
);

-- ------------------------------------------------------------------------------
-- Таблица devices (Устройства)
-- Одно устройство принадлежит одному клиенту. 
-- Связь 1:N. Удалять клиента с устройствами нельзя (ON DELETE RESTRICT).
-- ------------------------------------------------------------------------------
CREATE TABLE devices (
    id         SERIAL PRIMARY KEY,
    client_id  INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    type       VARCHAR(80) NOT NULL,             -- Ноутбук, Смартфон и т.д.
    brand      VARCHAR(80),                      -- Производитель (Apple, Asus)
    model      VARCHAR(80),                      -- Название модели
    serial     VARCHAR(80) UNIQUE NOT NULL       -- Серийный номер (уникален)
);

-- ------------------------------------------------------------------------------
-- Таблица employees (Сотрудники)
-- Справочник работников сервисного центра (мастера, менеджеры).
-- ------------------------------------------------------------------------------
CREATE TABLE employees (
    id         SERIAL PRIMARY KEY,
    full_name  VARCHAR(200) NOT NULL,
    role       VARCHAR(80) NOT NULL
);

-- ------------------------------------------------------------------------------
-- Таблица services (Услуги)
-- Прайс-лист сервисного центра. Цена не может быть отрицательной.
-- ------------------------------------------------------------------------------
CREATE TABLE services (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(200) NOT NULL,
    current_price DECIMAL(10,2) NOT NULL CHECK (current_price >= 0)
);

-- ------------------------------------------------------------------------------
-- Таблица orders (Заказы)
-- Связывает устройство и ответственного сотрудника.
-- Содержит логику статусов и дат завершения (CHECK).
-- ------------------------------------------------------------------------------
CREATE TABLE orders (
    id               SERIAL PRIMARY KEY,
    device_id        INT NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    employee_id      INT NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
    order_date       DATE NOT NULL,
    planned_end_date DATE,
    actual_end_date  DATE,
    status           VARCHAR(20) NOT NULL CHECK (status IN ('accepted', 'in_progress', 'completed', 'cancelled')),
    created_at       TIMESTAMP NOT NULL DEFAULT now(),
    -- Бизнес-логика: если заказ завершен, дата ОБЯЗАНА быть.
    -- Если статус другой, даты быть НЕ ДОЛЖНО.
    CONSTRAINT chk_orders_completed CHECK (
        (status = 'completed' AND actual_end_date IS NOT NULL) OR 
        (status <> 'completed' AND actual_end_date IS NULL)
    )
);

-- ------------------------------------------------------------------------------
-- Таблица order_services (Позиции заказов)
-- Связь M:N между заказами и услугами.
-- При удалении заказа позиции удаляются (CASCADE).
-- Услугу из прайса удалить нельзя, если она где-то заказана (RESTRICT).
-- ------------------------------------------------------------------------------
CREATE TABLE order_services (
    id             SERIAL PRIMARY KEY,
    order_id       INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    service_id     INT NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
    quantity       SMALLINT NOT NULL CHECK (quantity > 0),
    price_at_order DECIMAL(10,2) NOT NULL CHECK (price_at_order >= 0) -- Историческая цена!
);