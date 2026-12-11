-- sql/02_schema.sql · День 01 · Шесть таблиц по описанной модели (design/data_dictionary.md)
-- Подключение: service_center. Порядок — по зависимостям (как в разделе «Как читать
-- диаграмму при сдаче» словаря): справочники без ссылок (clients, employees, services) ->
-- устройства и заказы (со ссылками) -> позиции заказа (ссылаются на обе таблицы, последние).

CREATE SCHEMA sc AUTHORIZATION CURRENT_USER;
SET search_path TO sc;

CREATE TABLE sc.clients(
    id          SERIAL PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    phone       VARCHAR(20)  NOT NULL UNIQUE,
    email       VARCHAR(150),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE sc.employees(
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    role      VARCHAR(50)
);

CREATE TABLE sc.services(
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(150) NOT NULL UNIQUE,
    current_price NUMERIC(10,2) NOT NULL CHECK (current_price >= 0)
);

CREATE TABLE sc.devices(
    id       SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES sc.clients(id) ON DELETE RESTRICT,
    type     VARCHAR(50) NOT NULL,
    brand    VARCHAR(50),
    model    VARCHAR(100),
    serial   VARCHAR(100) UNIQUE
);

CREATE TABLE sc.orders(
    id               SERIAL PRIMARY KEY,
    device_id        INT NOT NULL REFERENCES sc.devices(id) ON DELETE RESTRICT,
    employee_id      INT NOT NULL REFERENCES sc.employees(id) ON DELETE RESTRICT,
    order_date       DATE NOT NULL,
    planned_end_date DATE,
    actual_end_date  DATE,
    status           VARCHAR(20) NOT NULL
                     CHECK (status IN ('accepted','in_progress','completed','cancelled')),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT chk_completed_requires_actual_date CHECK (
        (status = 'completed' AND actual_end_date IS NOT NULL) OR
        (status <> 'completed' AND actual_end_date IS NULL)
    )
);

CREATE TABLE sc.order_services(
    order_id       INT NOT NULL REFERENCES sc.orders(id) ON DELETE CASCADE,
    service_id     INT NOT NULL REFERENCES sc.services(id) ON DELETE RESTRICT,
    quantity       SMALLINT NOT NULL CHECK (quantity > 0),
    price_at_order NUMERIC(10,2) NOT NULL CHECK (price_at_order >= 0),
    PRIMARY KEY (order_id, service_id)
);