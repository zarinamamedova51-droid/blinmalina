-- УП 11.01 — Схема, таблицы, ключи, ограничения

CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

CREATE TABLE clients (
    id          SERIAL PRIMARY KEY,
    full_name   VARCHAR(200) NOT NULL,
    phone       VARCHAR(32) UNIQUE NOT NULL,
    email       VARCHAR(200),
    created_at  TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE devices (
    id         SERIAL PRIMARY KEY,
    client_id  INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    type       VARCHAR(80) NOT NULL,
    brand      VARCHAR(80),
    model      VARCHAR(80),
    serial     VARCHAR(80) UNIQUE NOT NULL
);

CREATE TABLE employees (
    id         SERIAL PRIMARY KEY,
    full_name  VARCHAR(200) NOT NULL,
    role       VARCHAR(80) NOT NULL
);

CREATE TABLE services (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(200) NOT NULL,
    current_price DECIMAL(10,2) NOT NULL CHECK (current_price >= 0)
);

CREATE TABLE orders (
    id               SERIAL PRIMARY KEY,
    device_id        INT NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    employee_id      INT NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
    order_date       DATE NOT NULL,
    planned_end_date DATE,
    actual_end_date  DATE,
    status           VARCHAR(20) NOT NULL
                     CHECK (status IN ('accepted','in_progress','completed','cancelled')),
    created_at       TIMESTAMP NOT NULL DEFAULT now(),
    CONSTRAINT chk_orders_completed CHECK (
        (status = 'completed' AND actual_end_date IS NOT NULL) OR
        (status <> 'completed' AND actual_end_date IS NULL)
    )
);

CREATE TABLE order_services (
    id             SERIAL PRIMARY KEY,
    order_id       INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    service_id     INT NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
    quantity       SMALLINT NOT NULL CHECK (quantity > 0),
    price_at_order DECIMAL(10,2) NOT NULL CHECK (price_at_order >= 0)
);