-- sql/06_benchmark_data.sql · День 03 · Нагрузочный набор (заказов >= 10 000)
-- Генерация SQL (generate_series допускается ТЗ). Зависимости корректны:
-- device_id/employee_id берутся ТОЛЬКО из существующих строк схемы.
-- Число N не выдумывается: сколько не хватает до 10 000 после 03_seed.sql — из вывода шага 1.

-- Шаг 1 · Фактическое число заказов после основного набора:
--   SELECT count(*) FROM sc.orders;  -> M (после 03_seed это 50; взять из вывода, не выдумывать)

-- Шаг 2 · Довести заказы до >= 10 000 (разнообразие дат и ключей для селективных условий):
INSERT INTO sc.orders (device_id, employee_id, order_date, planned_end_date, status)
SELECT
    (SELECT id FROM sc.devices   ORDER BY random() LIMIT 1),   -- существующий device_id
    (SELECT id FROM sc.employees ORDER BY random() LIMIT 1),   -- существующий employee_id
    (CURRENT_DATE - (random() * 400)::int),                    -- разнообразные даты в диапазоне ~400 дней
    NULL,                                                      -- плановая дата не обязательна (ТЗ)
    (ARRAY['accepted','in_progress','completed','cancelled'])[1 + (random() * 3)::int]
FROM generate_series(1, 10000 - (SELECT count(*) FROM sc.orders)) AS g(n);
-- 10000 - M берётся из шага 1; если заказов уже >= 10 000 — generate_series(1,0) не вставит ничего

-- Шаг 3 · Позиции к ЧАСТИ новых заказов (без нарушения CHECK > 0 и CHECK >= 0):
--   существующие service_id; price_at_order = services.current_price на момент вставки (фиксируется, не пересчитывается)
INSERT INTO sc.order_services (order_id, service_id, quantity, price_at_order)
SELECT o.id,
       (SELECT id FROM sc.services ORDER BY random() LIMIT 1),
       1 + (random() * 2)::int,                                -- 1..3, CHECK quantity > 0 соблюдён
       (SELECT current_price FROM sc.services ORDER BY random() LIMIT 1)
FROM sc.orders o
WHERE o.order_date >= CURRENT_DATE - 30                        -- позиции только у недавних заказов (часть)
  AND o.id > 50                                                -- основной набор (первые 50) не трогать
ON CONFLICT DO NOTHING;                                        -- составной PK: дубль услуги в заказе не пройдёт

-- Шаг 4 · Контроль после вставки (фактическое число — в evidence/acceptance.md, не выдумывать):
--   SELECT count(*) FROM sc.orders;          -> >= 10000
--   SELECT count(*) FROM sc.order_services;  -> фактическое (после 03_seed было 100)
ANALYZE sc.orders;
ANALYZE sc.order_services;
ANALYZE sc.clients;
ANALYZE sc.devices;