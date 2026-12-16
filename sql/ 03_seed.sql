-- УП 11.01 — Демонстрационный набор
-- 20 клиентов, 30 устройств, 5 сотрудников, 10 услуг, 50 заказов, 100 позиций

SET search_path TO service_center, public;

INSERT INTO clients (full_name, phone, email)
SELECT 'Клиент ' || i,
       '+7900' || lpad(i::text, 7, '0'),
       'client' || i || '@example.com'
FROM generate_series(1, 20) i;

INSERT INTO devices (client_id, type, brand, model, serial)
SELECT (i % 20) + 1,
       CASE WHEN i % 3 = 0 THEN 'Ноутбук'
            WHEN i % 3 = 1 THEN 'Смартфон'
            ELSE 'Планшет' END,
       'Brand' || i,
       'Model' || i,
       'SN-' || lpad(i::text, 5, '0')
FROM generate_series(1, 30) i;

INSERT INTO employees (full_name, role) VALUES
('Иванов Алексей', 'Мастер-приёмщик'),
('Петров Дмитрий', 'Старший техник'),
('Сидорова Анна', 'Техник'),
('Кузнецов Игорь', 'Менеджер'),
('Морозова Елена', 'Техник');

INSERT INTO services (name, current_price) VALUES
('Диагностика', 800.00),
('Замена экрана', 6500.00),
('Замена АКБ', 3200.00),
('Чистка от пыли', 1500.00),
('Переустановка ОС', 2500.00),
('Восстановление данных', 4000.00),
('Замена разъёма', 1800.00),
('Пайка микросхем', 3500.00),
('Замена клавиатуры', 3000.00),
('Настройка ПО', 900.00);

INSERT INTO orders (device_id, employee_id, order_date, planned_end_date, actual_end_date, status)
SELECT (i % 30) + 1,
       (i % 4) + 1,
       DATE '2026-01-01' + (i % 60),
       DATE '2026-01-01' + (i % 60) + 7,
       CASE WHEN i % 4 = 0 THEN DATE '2026-01-01' + (i % 60) + 3 ELSE NULL END,
       CASE WHEN i % 4 = 0 THEN 'completed'
            WHEN i % 4 = 1 THEN 'in_progress'
            WHEN i % 4 = 2 THEN 'accepted'
            ELSE 'cancelled' END
FROM generate_series(1, 50) i;

INSERT INTO order_services (order_id, service_id, quantity, price_at_order)
SELECT o.id,
       (o.id % 10) + 1,
       1,
       s.current_price
FROM orders o
JOIN services s ON s.id = (o.id % 10) + 1
CROSS JOIN generate_series(1, 2);