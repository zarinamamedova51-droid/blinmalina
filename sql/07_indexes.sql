-- УП 11.01 — Индексы

SET search_path TO service_center, public;

CREATE INDEX idx_order_services_order_id ON order_services(order_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_orders_status_date ON orders(status, order_date);