INSERT INTO sc.orders (device_id, employee_id, order_date, status)
SELECT
    (SELECT id FROM sc.devices   ORDER BY random() LIMIT 1),
    (SELECT id FROM sc.employees ORDER BY random() LIMIT 1),
    (CURRENT_DATE - (random() * 400)::int),
    (ARRAY['accepted','in_progress','completed','cancelled'])[1 + (random()*3)::int]
FROM generate_series(1, 10000 - (SELECT count(*) FROM sc.orders)) AS g(n);
